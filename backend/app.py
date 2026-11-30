"""SIGATI académico para MySQL 8.4 / Laragon. Solo datos simulados, uso local."""
import csv
import io
import os
from collections import Counter
from datetime import datetime, timedelta, timezone
from functools import wraps
from secrets import token_urlsafe
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import text
load_dotenv(Path(__file__).resolve().parent.parent / ".env")

from flask import Flask, Response, jsonify, request, session
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import func
from werkzeug.security import check_password_hash, generate_password_hash
from rules import priority

db = SQLAlchemy()

class Role(db.Model):
    __tablename__ = 'roles'
    id_rol = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(50), unique=True, nullable=False)
    descripcion = db.Column(db.String(200))

class Service(db.Model):
    __tablename__ = 'servicios'
    id_servicio = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(100), unique=True, nullable=False)
    criticidad = db.Column(db.SmallInteger, nullable=False, default=1)
    descripcion = db.Column(db.String(200))
    activo = db.Column(db.Boolean, nullable=False, default=True)

class Category(db.Model):
    __tablename__ = 'categorias'
    id_categoria = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(100), unique=True, nullable=False)
    descripcion = db.Column(db.String(200))
    activo = db.Column(db.Boolean, nullable=False, default=True)

class Status(db.Model):
    __tablename__ = 'estados'
    id_estado = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(50), unique=True, nullable=False)
    descripcion = db.Column(db.String(200))

class Priority(db.Model):
    __tablename__ = 'prioridades'
    id_prioridad = db.Column(db.Integer, primary_key=True)
    nombre = db.Column(db.String(30), unique=True, nullable=False)
    puntaje = db.Column(db.SmallInteger, nullable=False, unique=True)
    descripcion = db.Column(db.String(150))

class User(db.Model):
    __tablename__ = 'usuarios'
    id_usuario = db.Column(db.Integer, primary_key=True)
    id_rol = db.Column(db.Integer, db.ForeignKey('roles.id_rol'), nullable=False)
    id_servicio = db.Column(db.Integer, db.ForeignKey('servicios.id_servicio'))
    nombre = db.Column(db.String(100), nullable=False)
    correo = db.Column(db.String(150), unique=True, nullable=False)
    clave_hash = db.Column(db.String(255), nullable=False)
    activo = db.Column(db.Boolean, nullable=False, default=True)
    fecha_creacion = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    rol = db.relationship('Role')
    servicio = db.relationship('Service')

class Asset(db.Model):
    __tablename__ = 'activos'
    id_activo = db.Column(db.Integer, primary_key=True)
    id_servicio = db.Column(db.Integer, db.ForeignKey('servicios.id_servicio'), nullable=False)
    codigo = db.Column(db.String(30), nullable=False, unique=True)
    tipo = db.Column(db.String(50), nullable=False)
    marca = db.Column(db.String(60))
    modelo = db.Column(db.String(100), nullable=False)
    ubicacion = db.Column(db.String(150), nullable=False)
    estado = db.Column(db.String(30), nullable=False, default='Operativo')
    fecha_registro = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    servicio = db.relationship('Service')

class Ticket(db.Model):
    __tablename__ = 'tickets'
    id_ticket = db.Column(db.Integer, primary_key=True)
    id_usuario = db.Column(db.Integer, db.ForeignKey('usuarios.id_usuario'), nullable=False)
    id_servicio = db.Column(db.Integer, db.ForeignKey('servicios.id_servicio'), nullable=False)
    id_categoria = db.Column(db.Integer, db.ForeignKey('categorias.id_categoria'), nullable=False)
    id_prioridad = db.Column(db.Integer, db.ForeignKey('prioridades.id_prioridad'), nullable=False)
    id_estado = db.Column(db.Integer, db.ForeignKey('estados.id_estado'), nullable=False)
    id_activo = db.Column(db.Integer, db.ForeignKey('activos.id_activo'))
    asunto = db.Column(db.String(150), nullable=False)
    descripcion = db.Column(db.Text, nullable=False)
    gravedad = db.Column(db.SmallInteger, nullable=False)
    fecha_creacion = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    solucion = db.Column(db.Text)
    fecha_cierre = db.Column(db.DateTime)
    usuario = db.relationship('User')
    servicio = db.relationship('Service')
    categoria = db.relationship('Category')
    estado = db.relationship('Status')
    prioridad = db.relationship('Priority')
    activo = db.relationship('Asset')

class Assignment(db.Model):
    __tablename__ = 'asignaciones'
    id_asignacion = db.Column(db.Integer, primary_key=True)
    id_ticket = db.Column(db.Integer, db.ForeignKey('tickets.id_ticket'), nullable=False)
    id_tecnico = db.Column(db.Integer, db.ForeignKey('usuarios.id_usuario'), nullable=False)
    fecha = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    vigente = db.Column(db.Boolean, nullable=False, default=True)
    tecnico = db.relationship('User')

class Comment(db.Model):
    __tablename__ = 'comentarios'
    id_comentario = db.Column(db.Integer, primary_key=True)
    id_ticket = db.Column(db.Integer, db.ForeignKey('tickets.id_ticket'), nullable=False)
    id_usuario = db.Column(db.Integer, db.ForeignKey('usuarios.id_usuario'), nullable=False)
    texto = db.Column(db.Text, nullable=False)
    fecha = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    autor = db.relationship('User')

class Movement(db.Model):
    __tablename__ = 'movimientos_ticket'
    id_movimiento = db.Column(db.Integer, primary_key=True)
    id_ticket = db.Column(db.Integer, db.ForeignKey('tickets.id_ticket'), nullable=False)
    id_usuario = db.Column(db.Integer, db.ForeignKey('usuarios.id_usuario'), nullable=False)
    tipo_cambio = db.Column(db.String(50), nullable=False)
    detalle = db.Column(db.Text, nullable=False)
    fecha = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    autor = db.relationship('User')

ROLE_MAP = {'solicitante': 'solicitante', 'tecnico ti': 'tecnico', 'técnico ti': 'tecnico', 'técnico': 'tecnico', 'administrador ti': 'administrador', 'administrador': 'administrador'}

def role_of(user):
    return ROLE_MAP.get(user.rol.nombre.strip().lower(), user.rol.nombre.strip().lower())

def error(message, status=400):
    return jsonify(error=message), status

def now_naive():
    return datetime.utcnow()

def active_assignment(ticket_id):
    return Assignment.query.filter_by(id_ticket=ticket_id, vigente=True).order_by(Assignment.id_asignacion.desc()).first()

def serialize_ticket(t):
    a=active_assignment(t.id_ticket)
    return {'id':t.id_ticket,'asunto':t.asunto,'descripcion':t.descripcion,'fecha':t.fecha_creacion.isoformat(),
            'estado':t.estado.nombre,'estado_id':t.id_estado,'prioridad':t.prioridad.nombre,
            'servicio':t.servicio.nombre,'servicio_id':t.id_servicio,'categoria':t.categoria.nombre,
            'gravedad':t.gravedad,'usuario':t.id_usuario,'activo':t.id_activo,
            'tecnico':a.id_tecnico if a else None,'tecnico_nombre':a.tecnico.nombre if a else None,
            'solucion':t.solucion,'fecha_cierre':t.fecha_cierre.isoformat() if t.fecha_cierre else None}

def serialize_user(u):
    return {'id':u.id_usuario,'nombre':u.nombre,'correo':u.correo,'rol':u.rol.nombre,'perfil':role_of(u),
            'servicio_id':u.id_servicio,'servicio_nombre':u.servicio.nombre if u.servicio else None,'activo':u.activo}


def create_app(test_config=None):
    app=Flask(__name__)
    app.config.update(
        SECRET_KEY=os.getenv('SIGATI_SECRET_KEY', 'sigati-solo-local-cambiar-esta-clave'),
        SQLALCHEMY_DATABASE_URI=os.getenv('DATABASE_URL','sqlite:///sigati_prueba_local.db'),
        SQLALCHEMY_TRACK_MODIFICATIONS=False,
        SESSION_COOKIE_HTTPONLY=True,SESSION_COOKIE_SAMESITE='Lax',SESSION_COOKIE_SECURE=False,
        PERMANENT_SESSION_LIFETIME=timedelta(hours=8),
    )
    if test_config: app.config.update(test_config)
    if not test_config and not os.getenv('DATABASE_URL'):
        raise RuntimeError('Configure DATABASE_URL apuntando a MySQL sigati_db antes de iniciar Flask. Consulte README.')
    db.init_app(app)
    def current_user():
        uid=session.get('uid')
        return db.session.get(User,uid) if uid else None
    def require_user(profiles=None):
        def decorator(fn):
            @wraps(fn)
            def wrapped(*args,**kwargs):
                u=current_user()
                if not u or not u.activo: return error('Debe iniciar sesión',401)
                if profiles and role_of(u) not in profiles: return error('Acceso denegado para este perfil',403)
                return fn(*args,**kwargs)
            return wrapped
        return decorator
    @app.before_request
    def protect_mutations():
        if request.path.startswith('/api/') and request.method in ('POST','PUT','PATCH','DELETE') and request.path != '/api/login':
            if not session.get('uid'): return error('Debe iniciar sesión',401)
            if request.headers.get('X-CSRF-Token') != session.get('csrf'):
                return error('Token de sesión inválido; vuelva a ingresar',403)

    @app.get('/api/health')
    def health():
        try:
            db.session.execute(text('SELECT 1'))
            cantidad = db.session.execute(text("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE'")).scalar() if db.engine.dialect.name == 'mysql' else None
            return jsonify(status='ok',proyecto='SIGATI',conexion='operativa',tablas=cantidad)
        except Exception:
            app.logger.exception('No fue posible conectar con la base de datos')
            return error('No fue posible conectar con la base de datos; revise .env y Laragon',503)

    @app.post('/api/login')
    def login():
        b=request.get_json(silent=True) or {}
        correo=str(b.get('correo','')).strip().lower()
        u=User.query.filter(func.lower(User.correo)==correo).first()
        if not u or not u.activo or not check_password_hash(u.clave_hash,str(b.get('password',''))):
            return error('Correo o contraseña no válidos',401)
        session.clear();session['uid']=u.id_usuario;session['csrf']=token_urlsafe(32);session.permanent=True
        return jsonify(usuario=serialize_user(u),csrf=session['csrf'])

    @app.post('/api/logout')
    @require_user()
    def logout(): session.clear();return jsonify(ok=True)

    @app.get('/api/me')
    @require_user()
    def me():return jsonify(usuario=serialize_user(current_user()),csrf=session['csrf'])

    @app.get('/api/catalogos')
    @require_user()
    def catalogs():
        return jsonify(servicios=[{'id':x.id_servicio,'nombre':x.nombre,'criticidad':x.criticidad} for x in Service.query.filter_by(activo=True).order_by(Service.nombre)],
                      categorias=[{'id':x.id_categoria,'nombre':x.nombre} for x in Category.query.filter_by(activo=True).order_by(Category.nombre)],
                      estados=[{'id':x.id_estado,'nombre':x.nombre} for x in Status.query.order_by(Status.id_estado)],
                      prioridades=[{'id':x.id_prioridad,'nombre':x.nombre} for x in Priority.query.order_by(Priority.puntaje)],
                      activos=[{'id':a.id_activo,'codigo':a.codigo,'servicio':a.id_servicio,'modelo':a.modelo} for a in Asset.query.order_by(Asset.codigo)],
                      tecnicos=[serialize_user(u) for u in User.query.join(Role).filter(User.activo.is_(True)).all() if role_of(u) in ('tecnico','administrador')])

    def can_view(u,t):
        p=role_of(u)
        return p=='administrador' or (p=='solicitante' and t.id_usuario==u.id_usuario) or (p=='tecnico' and (active_assignment(t.id_ticket) is not None and active_assignment(t.id_ticket).id_tecnico==u.id_usuario))

    @app.get('/api/tickets')
    @require_user()
    def list_tickets():
        u=current_user();p=role_of(u)
        q=Ticket.query
        if p=='solicitante':q=q.filter_by(id_usuario=u.id_usuario)
        if p=='tecnico':
            assigned=db.session.query(Assignment.id_ticket).filter_by(id_tecnico=u.id_usuario,vigente=True)
            q=q.filter(Ticket.id_ticket.in_(assigned))
        if request.args.get('estado'):
            q=q.join(Status).filter(Status.nombre==request.args['estado'])
        if request.args.get('servicio'):
            try:q=q.filter(Ticket.id_servicio==int(request.args['servicio']))
            except ValueError:return error('Servicio inválido')
        return jsonify([serialize_ticket(t) for t in q.order_by(Ticket.id_ticket.desc()).limit(500)])

    @app.get('/api/tickets/<int:tid>')
    @require_user()
    def ticket_detail(tid):
        t=db.session.get(Ticket,tid);u=current_user()
        if not t:return error('Ticket inexistente',404)
        if not can_view(u,t):return error('Sin permiso para consultar este ticket',403)
        comments=Comment.query.filter_by(id_ticket=tid).order_by(Comment.fecha).all()
        movements=Movement.query.filter_by(id_ticket=tid).order_by(Movement.fecha).all()
        data=serialize_ticket(t)
        data['comentarios']=[{'autor':c.autor.nombre,'texto':c.texto,'fecha':c.fecha.isoformat()} for c in comments]
        data['movimientos']=[{'autor':m.autor.nombre,'tipo':m.tipo_cambio,'detalle':m.detalle,'fecha':m.fecha.isoformat()} for m in movements]
        return jsonify(data)

    @app.post('/api/tickets')
    @require_user()
    def create_ticket():
        u=current_user();b=request.get_json(silent=True) or {}
        try:
            sid=int(b['servicio']);cid=int(b['categoria']);severity=int(b['gravedad'])
            aid=int(b['activo']) if b.get('activo') else None
        except (TypeError,ValueError,KeyError):return error('Servicio, categoría o gravedad inválidos')
        service=db.session.get(Service,sid);cat=db.session.get(Category,cid)
        if not service or not service.activo or not cat or not cat.activo:return error('Servicio o categoría inválida')
        if role_of(u)=='solicitante':
            if not u.id_servicio: return error('La cuenta no tiene servicio asignado; contacte al administrador',403)
            if sid!=u.id_servicio: return error('No puede crear tickets para otro servicio',403)
        try:score,label=priority(service.criticidad,severity)
        except ValueError:return error('Gravedad fuera de rango (1 a 3)')
        subject=str(b.get('asunto','')).strip();detail=str(b.get('descripcion','')).strip()
        if not (5<=len(subject)<=150) or len(detail)<15:return error('Asunto 5–150 caracteres y descripción de al menos 15 caracteres')
        if aid:
            a=db.session.get(Asset,aid)
            if not a or a.id_servicio!=sid:return error('El equipo no pertenece al servicio seleccionado')
        # Comparar por puntaje evita fallas por acentos: Critica / Crítica.
        level = 3 if score == 9 else 2 if score >= 4 else 1
        pr=Priority.query.filter_by(puntaje=level).first()
        status=Status.query.filter(func.lower(Status.nombre)=='abierto').first()
        if not pr or not status:return error('Faltan prioridades o el estado Abierto; revise catálogos',500)
        t=Ticket(id_usuario=u.id_usuario,id_servicio=sid,id_categoria=cid,id_prioridad=pr.id_prioridad,
                 id_estado=status.id_estado,id_activo=aid,asunto=subject,descripcion=detail,gravedad=severity)
        db.session.add(t);db.session.flush()
        db.session.add(Movement(id_ticket=t.id_ticket,id_usuario=u.id_usuario,tipo_cambio='creacion',detalle=f'Ticket creado. Criticidad {service.criticidad} x gravedad {severity} = {score} ({label})'))
        db.session.commit()
        count=0
        if aid:
            since=now_naive()-timedelta(days=30)
            count=Ticket.query.filter(Ticket.id_activo==aid,Ticket.id_categoria==cid,Ticket.fecha_creacion>=since,Ticket.fecha_creacion<=now_naive()).count()
        return jsonify(ticket=serialize_ticket(t),alerta_recurrencia=count>=3,coincidencias=count),201

    @app.post('/api/tickets/<int:tid>/comentarios')
    @require_user()
    def add_comment(tid):
        t=db.session.get(Ticket,tid);u=current_user()
        if not t:return error('Ticket inexistente',404)
        if not can_view(u,t):return error('Sin permiso',403)
        body=request.get_json(silent=True) or {};text=str(body.get('texto','')).strip()
        if not text:return error('Debe escribir un comentario')
        db.session.add(Comment(id_ticket=tid,id_usuario=u.id_usuario,texto=text));db.session.commit()
        return jsonify(ok=True),201

    @app.post('/api/tickets/<int:tid>/asignar')
    @require_user(('administrador',))
    def assign(tid):
        t=db.session.get(Ticket,tid)
        if not t:return error('Ticket inexistente',404)
        b=request.get_json(silent=True) or {}
        try:tech=db.session.get(User,int(b.get('tecnico')))
        except (TypeError,ValueError):return error('Técnico inválido')
        if not tech or not tech.activo or role_of(tech) not in ('tecnico','administrador'):return error('Usuario no autorizado como técnico')
        if t.estado.nombre.strip().lower()=='cerrado':
            return error('No se puede asignar un ticket cerrado',409)
        old=active_assignment(tid)
        if old and old.id_tecnico==tech.id_usuario:
            return error('Este ticket ya está asignado a ese técnico. No se duplicó la asignación.',409)
        if old:
            old.vigente=False
        db.session.add(Assignment(id_ticket=tid,id_tecnico=tech.id_usuario,vigente=True))
        db.session.add(Movement(id_ticket=tid,id_usuario=current_user().id_usuario,tipo_cambio='asignacion',detalle=f'Ticket asignado a {tech.nombre}'))
        db.session.commit();return jsonify(ok=True,ticket=serialize_ticket(t))

    @app.post('/api/tickets/<int:tid>/estado')
    @require_user(('administrador','tecnico'))
    def change_status(tid):
        t=db.session.get(Ticket,tid);u=current_user()
        if not t:return error('Ticket inexistente',404)
        if role_of(u)=='tecnico' and not can_view(u,t):return error('No está asignado al ticket',403)
        b=request.get_json(silent=True) or {};name=str(b.get('estado','')).strip()
        status=Status.query.filter(func.lower(Status.nombre)==name.lower()).first()
        if not status:return error('Estado inválido')
        old=t.estado.nombre
        if old.lower()=='cerrado':return error('Un ticket cerrado no se modifica en este prototipo',409)
        if old.lower()==status.nombre.lower():return error('El ticket ya se encuentra en ese estado',409)
        if name.lower()=='cerrado':
            solution=str(b.get('solucion','')).strip()
            if not solution:return error('Debe registrar una solución antes de cerrar')
            t.solucion=solution;t.fecha_cierre=now_naive()
        t.id_estado=status.id_estado
        db.session.add(Movement(id_ticket=tid,id_usuario=u.id_usuario,tipo_cambio='estado',detalle=f'{old} -> {status.nombre}; solución: {t.solucion or "no aplica"}'))
        db.session.commit();return jsonify(ok=True,ticket=serialize_ticket(t))

    @app.post('/api/tickets/<int:tid>/prioridad')
    @require_user(('administrador','tecnico'))
    def change_priority(tid):
        t=db.session.get(Ticket,tid);u=current_user()
        if not t:return error('Ticket inexistente',404)
        if role_of(u)=='tecnico' and not can_view(u,t):return error('No está asignado al ticket',403)
        b=request.get_json(silent=True) or {}
        reason=str(b.get('motivo','')).strip()
        if len(reason)<5:return error('Motivo obligatorio (mínimo 5 caracteres)')
        requested=str(b.get('prioridad','')).strip().lower()
        level={'normal':1,'alta':2,'critica':3,'crítica':3}.get(requested)
        new=Priority.query.filter_by(puntaje=level).first() if level else None
        if not new:return error('Prioridad inválida')
        prev=t.prioridad.nombre;t.id_prioridad=new.id_prioridad
        db.session.add(Movement(id_ticket=tid,id_usuario=u.id_usuario,tipo_cambio='prioridad',detalle=f'{prev} -> {new.nombre}. Motivo: {reason}'))
        db.session.commit();return jsonify(ok=True,ticket=serialize_ticket(t))

    @app.get('/api/activos')
    @require_user()
    def assets():
        q=Asset.query.order_by(Asset.codigo)
        if role_of(current_user())=='solicitante':
            if not current_user().id_servicio: return jsonify([])
            q=q.filter_by(id_servicio=current_user().id_servicio)
        return jsonify([{'id':a.id_activo,'codigo':a.codigo,'tipo':a.tipo,'marca':a.marca,'modelo':a.modelo,'ubicacion':a.ubicacion,'estado':a.estado,'servicio_id':a.id_servicio,'servicio':a.servicio.nombre} for a in q.all()])

    @app.post('/api/activos')
    @require_user(('administrador',))
    def add_asset():
        b=request.get_json(silent=True) or {}
        try:sid=int(b['servicio'])
        except (TypeError,KeyError,ValueError):return error('Servicio inválido')
        if not db.session.get(Service,sid):return error('Servicio no existe')
        code=str(b.get('codigo','')).strip();kind=str(b.get('tipo','')).strip();model=str(b.get('modelo','')).strip();place=str(b.get('ubicacion','')).strip()
        if not all((code,kind,model,place)):return error('Complete los campos obligatorios')
        if Asset.query.filter(func.lower(Asset.codigo)==code.lower()).first():return error('Código de activo duplicado',409)
        a=Asset(id_servicio=sid,codigo=code,tipo=kind,marca=str(b.get('marca','')).strip() or None,modelo=model,ubicacion=place,estado='Operativo')
        db.session.add(a);db.session.commit();return jsonify(id=a.id_activo,codigo=a.codigo),201

    @app.put('/api/activos/<int:aid>')
    @require_user(('administrador',))
    def edit_asset(aid):
        a=db.session.get(Asset,aid)
        if not a:return error('Activo inexistente',404)
        b=request.get_json(silent=True) or {}
        for key in ('tipo','modelo','ubicacion','marca','estado'):
            if key in b:
                value=str(b[key]).strip()
                if key in ('tipo','modelo','ubicacion','estado') and not value:return error(f'{key} obligatorio')
                setattr(a,key,value or None)
        db.session.commit();return jsonify(ok=True)

    @app.get('/api/usuarios')
    @require_user(('administrador',))
    def users():return jsonify([serialize_user(u) for u in User.query.order_by(User.nombre).all()])

    @app.post('/api/usuarios')
    @require_user(('administrador',))
    def add_user():
        b=request.get_json(silent=True) or {}
        name=str(b.get('nombre','')).strip();mail=str(b.get('correo','')).strip().lower();password=str(b.get('password',''))
        if not name or '@' not in mail or len(password)<10:return error('Nombre, correo válido y contraseña de al menos 10 caracteres requeridos')
        if User.query.filter(func.lower(User.correo)==mail).first():return error('Correo duplicado',409)
        try:rid=int(b.get('rol'));sid=int(b.get('servicio')) if b.get('servicio') else None
        except (TypeError,ValueError):return error('Rol o servicio inválido')
        role=db.session.get(Role,rid)
        if not role or (sid and not db.session.get(Service,sid)):return error('Rol o servicio inexistente')
        if ROLE_MAP.get(role.nombre.strip().lower())=='solicitante' and not sid:
            return error('Los solicitantes deben tener un servicio asociado')
        u=User(id_rol=rid,id_servicio=sid,nombre=name,correo=mail,clave_hash=generate_password_hash(password),activo=True)
        db.session.add(u);db.session.commit();return jsonify(usuario=serialize_user(u)),201

    @app.put('/api/usuarios/<int:uid>')
    @require_user(('administrador',))
    def edit_user(uid):
        u=db.session.get(User,uid)
        if not u:return error('Usuario inexistente',404)
        b=request.get_json(silent=True) or {}
        if 'activo' in b:
            if not isinstance(b['activo'],bool):return error('El estado debe ser verdadero o falso')
            if uid==current_user().id_usuario and not b['activo']:return error('No puede desactivar su propia cuenta')
            u.activo=b['activo']
        if 'nombre' in b:
            name=str(b['nombre']).strip()
            if not name:return error('Nombre obligatorio')
            u.nombre=name
        if 'servicio' in b:
            try:sid=int(b['servicio']) if b['servicio'] else None
            except (TypeError,ValueError):return error('Servicio inválido')
            if sid and not db.session.get(Service,sid):return error('Servicio inexistente')
            u.id_servicio=sid
        db.session.commit()
        return jsonify(usuario=serialize_user(u))

    @app.put('/api/servicios/<int:sid>')
    @require_user(('administrador',))
    def edit_service(sid):
        s=db.session.get(Service,sid)
        if not s:return error('Servicio inexistente',404)
        b=request.get_json(silent=True) or {}
        if 'criticidad' in b:
            try:c=int(b['criticidad'])
            except (TypeError,ValueError):return error('Criticidad inválida')
            if c not in (1,2,3):return error('La criticidad debe estar entre 1 y 3')
            s.criticidad=c
        db.session.commit()
        return jsonify(id=s.id_servicio,nombre=s.nombre,criticidad=s.criticidad)

    @app.get('/api/roles')
    @require_user(('administrador',))
    def roles():return jsonify([{'id':r.id_rol,'nombre':r.nombre} for r in Role.query.all()])

    @app.get('/api/analitica')
    @require_user(('administrador','tecnico'))
    def analytics():
        u=current_user();q=Ticket.query
        if role_of(u)=='tecnico':q=q.filter(Ticket.id_ticket.in_(db.session.query(Assignment.id_ticket).filter_by(id_tecnico=u.id_usuario,vigente=True)))
        if request.args.get('desde'):
            try:q=q.filter(Ticket.fecha_creacion>=datetime.strptime(request.args['desde'],'%Y-%m-%d'))
            except ValueError:return error('Fecha desde inválida')
        if request.args.get('hasta'):
            try:q=q.filter(Ticket.fecha_creacion<datetime.strptime(request.args['hasta'],'%Y-%m-%d')+timedelta(days=1))
            except ValueError:return error('Fecha hasta inválida')
        if request.args.get('servicio'):
            try:q=q.filter(Ticket.id_servicio==int(request.args['servicio']))
            except ValueError:return error('Servicio inválido')
        if request.args.get('estado'):q=q.join(Status).filter(Status.nombre==request.args['estado'])
        ts=q.all();times=[(t.fecha_cierre-t.fecha_creacion).total_seconds()/3600 for t in ts if t.fecha_cierre and t.fecha_creacion]
        return jsonify(total=len(ts),por_estado=dict(Counter(t.estado.nombre for t in ts)),por_servicio=dict(Counter(t.servicio.nombre for t in ts)),
                      por_prioridad=dict(Counter(t.prioridad.nombre for t in ts)),horas_promedio=round(sum(times)/len(times),2) if times else None)

    @app.get('/api/reportes/tickets.csv')
    @require_user(('administrador','tecnico'))
    def csv_report():
        u=current_user();q=Ticket.query
        if role_of(u)=='tecnico':q=q.filter(Ticket.id_ticket.in_(db.session.query(Assignment.id_ticket).filter_by(id_tecnico=u.id_usuario,vigente=True)))
        if request.args.get('servicio'):
            try:q=q.filter(Ticket.id_servicio==int(request.args['servicio']))
            except ValueError:return error('Servicio inválido')
        if request.args.get('estado'):q=q.join(Status).filter(Status.nombre==request.args['estado'])
        ts=q.order_by(Ticket.id_ticket).all();out=io.StringIO();writer=csv.writer(out)
        writer.writerow(['ticket','asunto','servicio','categoria','estado','prioridad','fecha'])
        for t in ts:writer.writerow([t.id_ticket,t.asunto,t.servicio.nombre,t.categoria.nombre,t.estado.nombre,t.prioridad.nombre,t.fecha_creacion.isoformat()])
        return Response('\ufeff'+out.getvalue(),mimetype='text/csv',headers={'Content-Disposition':'attachment; filename=sigati_tickets.csv'})

    @app.cli.command('seed-demo')
    def seed_demo():
        """Crea SOLO usuarios y un activo ficticios, sin borrar catálogos ya cargados."""
        # No llamar create_all: MySQL ya tiene las 11 tablas del diccionario.
        roles={ROLE_MAP.get(r.nombre.strip().lower()):r for r in Role.query.all()}
        if not {'solicitante','tecnico','administrador'}.issubset(roles):
            raise RuntimeError('Faltan roles. Ejecute primero los INSERT de catálogos de SIGATI.')
        s=Service.query.order_by(Service.id_servicio).first()
        if not s:raise RuntimeError('Faltan servicios. Cargue los catálogos iniciales.')
        for mail,name,p,service in [('funcionario@demo.local','Funcionario Demo','solicitante',s.id_servicio),
                                    ('tecnico@demo.local','Técnico Demo','tecnico',None),
                                    ('admin@demo.local','Administrador Demo','administrador',None)]:
            if not User.query.filter_by(correo=mail).first():
                db.session.add(User(nombre=name,correo=mail,id_rol=roles[p].id_rol,id_servicio=service,
                                    clave_hash=generate_password_hash(os.getenv('SIGATI_DEMO_PASSWORD','Demo1234!')),activo=True))
        db.session.flush()
        if not Asset.query.filter_by(codigo='PC-DEMO-01').first():
            db.session.add(Asset(id_servicio=s.id_servicio,codigo='PC-DEMO-01',tipo='Computador',marca='Demo',
                                 modelo='Equipo ficticio',ubicacion='Unidad simulada',estado='Operativo'))
        db.session.commit()
        print('Usuarios ficticios creados sin borrar los catálogos existentes. Solo usar en localhost.')

    return app

if __name__ == '__main__':
    app=create_app()
    app.run(host='127.0.0.1',port=5000,debug=os.getenv('SIGATI_DEBUG')=='1')
