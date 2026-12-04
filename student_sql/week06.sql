-- IC6.1 -- Operators with recent completed missions
select o.id, o.name, o.country
from operators o
where o.deleted_at is null
and o.id in (
	select m.operator_id 
	from missions m 
	where m.status = 'completed'
	and m.started_at >= '2026-09-01' 
	and m.started_at < '2026-10-01'
)
order by o.id;

-- IC6.2 -- Five missions for planned-cost review
select m.id, m.cost,
	(
	select o.name
	from operators o
	where o.id = m.operator_id 
	) as operator_name
from missions m
where m.started_at < '2026-10-01' 
and (m.status = 'queued' or m.status is null)
and m.cost >= '100'
order by m.cost desc, m.id asc 
limit 5;

-- IC6.3 -- Operator contact availability
select
	o.id,
	o.email,
	case
		when o.email is null then 'null_email'
		when trim(o.email) = '' then 'blank_email'
		else 'available'
	end as contact_state
from operators o 
order by 
	case
		when o.email is null then 1
		when trim(o.email) = '' then 2
		else 3
	end,
	o.id


-- IC6.4 -- Country coverage for a robot training session
select 
	o.id,
	o.name,
	o.country 
from operators o 
where o.country = 'PL'
or o.country is null
order by 
	case
		when o.country = 'PL' then 1
		else 2
	end,
	o.id;
	 

-- IC6.5 -- Literal characters in robot model names
select 
	rm.id,
	rm.name,
	rm.unit_cost
from robot_models rm 
where rm."name" like '%!_%' escape '!'
or rm."name" like '%!%%' escape '!'
order by id;


-- IC6.6 -- Prioritize the mission review list
select
	m.id,
	m.status,
	m.started_at,
	m.cost
from missions m 
where m.started_at < '2026-10-01'
order by 
	case
		when m.status = 'queued' then 1
		when m.status is null then 2
		when m.status = 'completed' then 3
		when m.status = 'aborted' then 4
		else 5
	end,
	m.started_at asc nulls last,
	m.cost desc nulls last,
	m.id asc;

-- IC6.7 -- Age of completed mission records
select
	m.id,
	m.started_at,
	timestamp '2026-10-01' - m.started_at as age_days
from missions m 
where timestamp '2026-10-01' - m.started_at < interval '60 days'
order by m.started_at, m.id;


-- IC6.8 -- Registration to first completed mission
 select
 	o.id,
 	o.name,
 	o.registered_at,
 	(
 		select min (m.started_at)::date from missions m 
 		where m.operator_id = o.id
 		and m.status = 'completed'
 		and m.started_at < timestamp '2026-10-01') - o.registered_at::date as diff,
 	(
 		select min(m.started_at) from missions m 
 		where m.operator_id = o.id and m.status = 'completed' and m.started_at < timestamp '2026-10-01'
 		) as first_completed_at
 from operators o
 where o.registered_at >= timestamp '2026-01-01'
 and o.registered_at < timestamp '2026-10-01'
 order by o.id;
 	

-- IC6.9 -- Mission history without an abort
select
 o.id,
 o.name
from operators o 
where exists (
	select 1
	from missions m
	where m.operator_id = o.id
	and m.started_at < timestamp '2026-10-01'
)
and not exists (
	select 1
	from missions m
	where m.operator_id = o.id 
	and m.status = 'aborted'
	and m.started_at < timestamp '2026-10-01'
)
order by o.id;

-- IC6.10 -- Mission costs above an operator's baseline
-- Your SQL:


-- HW6.1 -- Explain operator email-quality issues
-- Your SQL:


-- HW6.2 -- The second mission-cost tier by country
select
	m.id,
	m.cost,
	(
	select o.country from operators o
	where m.operator_id = o.id
	) as country
from missions m
where m.started_at < timestamp '2026-10-01'
and m."cost" = (
	select max(m2.cost) from missions m2 
	where m2.started_at < timestamp '2026-10-01'
	and (
		select o2.country from operators o2 where o2.id = m2.operator_id 
	) = (
		select o.country from operators o where o.id = m.operator_id 
	)
	and m2."cost"  < (
	select max(m3."cost") from missions m3 where m3.started_at < timestamp '2026-10-01'
	and (
	select o3.country from operators o3 where o3.id = m3.operator_id 
	) = (
	select o.country from operators o where o.id = m.operator_id 
	)
)
);

-- HW6.3 -- An operator experience lifecycle
select
	o.id,
	(
	select MAX(m.started_at )from missions m
	where m.operator_id = o.id
	and m.status = 'completed'
	and m.started_at < timestamp '2026-10-01'
	) as last_completed_at,
	case
		when o.deleted_at < timestamp '2026-10-01' then 'deactivated'
		when o.registered_at >= timestamp '2026-09-01' and o.registered_at < timestamp '2026-10-01' then 'new'
		when 
		(
		select MAX(m.started_at )from missions m
		where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
		) < timestamp '2026-04-04' then 'dormant'
		when exists (
		select 1 from missions m where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
		) then 'experienced'
		else 'unproven'
	end as segment
from operators o
where o.registered_at < timestamp '2026-10-01'
order by o.id;


-- HW6.4 -- Mask operator contact details
-- Your SQL:


-- HW6.5 -- A mission's share of completed costs
select
	m.id,
	m.operator_id,
	m.cost,
	round(
		m."cost" * 100.0 / nullif((
		select sum(m2.cost)
		from missions m2
		where m2.operator_id = m.operator_id
		and m2.status = 'completed'
		and m2.started_at < timestamp '2026-10-01'
		),0),2) as mission_percentahe
from missions m 
join operators o on o.id = m.operator_id
where m.started_at >= timestamp '2026-09-01'
and m.started_at < timestamp '2026-10-01'
and m.status = 'completed'
order by o.id, m.id;

-- HW6.6 -- Robot models without a completed deployment
-- Your SQL:
select 
	rm.id,
	rm.name,
	rm.unit_cost
from robot_models rm
where not exists (
	select 1 
	from mission_robots mr where mr.robot_model_id = rm.id 
		and exists (
		select 1
		from missions m where m.id = mr.mission_id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
	)
)
order by rm.id;


-- HW6.7 -- Operators with a high abort share
-- Your SQL:
select 
	o.id,
	(
		select count(*)
		from missions m
		where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
	) as completed_mission_count,
	(
		select MIN(m.cost)
		from missions m 
		where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
	) as minimum_completed_cost,
	
	(	select MAX(m.cost)
		from missions m 
		where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
	) as maximum_completed_cost,
	
	(
		select MAX(m.cost) - min(m.cost)
		from missions m 
		where m.operator_id = o.id
		and m.status = 'completed'
		and m.started_at < timestamp '2026-10-01'
	) as cost_range
	from operators o
	order by cost_range desc nulls last, o.id;
	
	
-- HW6.8 -- Completed-mission cost ranges
-- Your SQL:


-- HW6.9 -- Gaps in completed-mission activity
-- Your SQL:


-- HW6.10 -- A seven-day operator activation report
-- Your SQL:

