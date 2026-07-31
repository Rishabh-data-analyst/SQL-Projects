use HospitalManagementSystem;
--List patients with their appointment doctor and reason.

select
concat(p.FName,' ',p.LName) as patient_name,
concat(d.FName,' ',d.LName) as doctor_name,
a.reason
from Patients p
join Appointment a on p.patient_Id = a.patient_Id
join Doctor d on a.doct_Id = d.doct_Id

--Show nurses who have assisted in bed admissions with patient names.
select
concat(n.FName,' ',n.LName) as nurse_name,
concat(p.FName,' ',p.LName) as patient_name,
br.admission_Date
from Nurse n
join BedRecords br on n.nurse_Id = br.nurse_Id
join Patients p on br.patient_Id = p.patient_Id

--List rooms used for surgeries, the surgeon, and the surgery type.

select r.room_No, concat(d.FName,' ' ,d.LName) as doctor_name, s.surgery_Type
from Room r
join Doctor d on r.dept_Id = d.dept_Id
join SurgeryRecord s on r.room_No = s.room_no

--List each department with the number of doctors assigned to it.

select d.dept_Name,
     count(dr.doct_Id) as total_doctor
from Department d
join Doctor dr on d.dept_Id = dr.dept_Id
group by d.dept_Name
order by total_doctor desc

--Show patients who had an appointment and were admitted to a bed.

select 
concat(p.FName,' ',p.LName) as patient_name,
a.appoIntment_Id, br.bed_No
from Patients p
join Appointment a on p.patient_Id = a.patient_Id
join BedRecords br on p.patient_Id = br.patient_Id

--We have a new patient for the Cardiology Ward and he/she wants a bed on a specific day.
--We want to find out which beds are empty in that ward on that particular day.

select b.bed_No, b.ward_No
from Bed b
join Ward w on b.ward_No = w.ward_No
join Department d on w.dept_Id = d.dept_Id
where d.dept_Name = 'Cardiology' and w.ward_No = 502 
and b.bed_No not in (select br.bed_No
                     from BedRecords br
                     where '2025-05-09' between br.admission_Date and br.discharge_Date
                     )

--There is a new virus in the city and the hospital is expecting more patients than a regular day. 
--Management wants to see if they can manage those with the current staff or not.
--They want to check upcoming appointments for each department on 4 June 2025.

select count(a.appoIntment_Id) as total_appointments, d.dept_Name
from Appointment a
join Doctor dr on a.doct_Id = dr.doct_Id
join  Department d on dr.dept_Id = d.dept_Id
where a.appointment_Date = '2025-06-04'
group by d.dept_Name

--A doctor is asking for a salary raise due to extra work in the previous month.
--Verify if he/she deserves a raise by retrieving their total appointments, total visits, total surgeries,and total shifts.

select 
concat(d.FName,' ',d.LName) as doctor_name,
   (select count(*)
    from Appointment a
    where a.doct_Id = d.doct_Id and a.appointment_Date
    between '2025-05-01' and '2025-05-30') as total_appointment,

   (select count(*)
    from MedicalRecord mr
    where mr.doct_Id = d.doct_Id and mr.visit_Date
    between '2025-05-01' and '2025-05-30') as total_visits,

   (select count(*)
    from SurgeryRecord sr
    where sr.surgeon_Id = d.doct_Id and sr.surgery_Date
    between '2025-05-01' and '2025-05-30') as total_surgeories,

   (select count(*)
    from StaffShift ss
    where ss.doct_Id= d.doct_Id and ss.shift_Date
    between '2025-05-01' and '2025-05-30') as total_sifts

from Doctor d
where d.doct_Id = 1002

--The hospital is analyzing its daily revenue and wants to calculate the revenue generated on 10 May 2025.
--(including appointment revenue, room revenue, and bed revenue).

select
sum(a.payment_amount) as appointment_revenue,
sum(rr.amount) as room_revenue,
sum(br.amount) as bed_revenue,
(sum(a.payment_amount) + sum(rr.amount) + sum(br.amount)) as total_revenue
from Appointment a
left join RoomRecords rr on rr.admission_Date = '2025-05-10'
left join BedRecords br on br.admission_Date = '2025-05-10'
where a.appointment_Date = '2025-05-10'

--The hospital decided to give some discounts to its old customers on some services.
--Identify patients who have visited the hospital more than 4 times in the past year.

select
p.patient_Id, 
concat(p.Fname,' ',p.LName) as patient_name,
count(mr.record_Id) as total_visits
from MedicalRecord mr
join Patients p on mr.patient_Id = p.patient_Id
where mr.visit_Date >= '2025-01-01'
group by p.patient_Id, concat(p.Fname,' ',p.LName)
having count(mr.record_Id)>4
order by total_visits

--Management received a report that a patient was given the wrong amount of anesthesia during surgery.
--Track which staff (surgeon, nurse, and helper) was present during the surgery of patient 967 on 16 May 2024 between 11 to 12 at night.

select 
concat(p.FName,' ',p.LName) as patient_name,
concat(d.FName,' ',d.LName) as surgeon_name,
concat(n.FName,' ',n.LName) as nurse_name,
concat(h.FName,' ',h.LName) as helper_name,
sr.surgery_type, sr.surgery_date, sr.start_time, sr.end_time, sr.notes
from SurgeryRecord sr
join Patients p on sr.patient_Id = p.patient_Id
join Doctor d on sr.surgeon_Id = d.doct_Id
join Nurse n on sr.nurse_Id = n.nurse_Id
join Helpers h on sr.helper_Id = h.helper_Id 
where sr.surgery_Date = '2024-05-16'
and sr.patient_Id = 967
and sr.start_Time = '23:15:52'
and sr.end_Time = '23:45:52'

--List all patients who have a follow-up appointment due this week, based on their last next_Visit from MedicalRecord.

select p.patient_Id, 
concat(p.FName,' ',p.LName) as patient_name, mr.next_Visit
from Patients p
join  MedicalRecord mr on p.patient_Id = mr.patient_Id
where mr.next_Visit is not null
and mr.next_Visit between '2025-05-01' and '2025-05-31'

--Find the most preferred payment method chosen by upper-class people (defined by users of super deluxe room types).

select rr.mode_of_payment,
count(*) as total_count
from RoomRecords rr
join Room r on rr.room_no = r.room_No
join Patients p on rr.patient_Id = p.patient_Id
join Appointment a on p.patient_Id = a.payment_amount
join Doctor d on a.doct_Id = d.doct_Id
where r.room_Type = 'Super Deluxe Room'
group by rr.mode_of_payment
order by total_count desc

--The hospital wants to analyze the performance of its surgeons' surgeries.
--Give the percentage of stable patients as per declared in the notes after surgery
select d.doct_Id,
concat(d.FName,' ',d.LName) as doctor_name,
count(*) as total_surgeries,
sum (case 
     when lower(sr.notes) like '%Stable%' then 1 else 0 end) as stable_patients,
round(cast(sum(case when lower(sr.notes) like '%Stable%' then 1 else 0 end) as float)*100/count(*),2) as stable_percentage
from Doctor d
join SurgeryRecord sr on d.doct_ID = sr.surgeon_Id
group by d.doct_Id, concat(d.FName,' ',d.LName)
order by stable_percentage desc
