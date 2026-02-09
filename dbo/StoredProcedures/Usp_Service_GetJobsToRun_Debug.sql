    
    
CREATE PROCEDURE [dbo].[Usp_Service_GetJobsToRun_Debug]    
AS    
BEGIN    
    
    
BEGIN TRY    
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON    
    
    
      
SELECT JobId     
  ,JobType    
  ,JobName    
  ,CommandText    
  ,SC.ScheduleType        
  ,'brajeshkumar@rangam.com' as  EmailTo    
  ,'brajeshkumar@rangam.com' as EmailCC    
  ,'brajeshkumar@rangam.com' as EmailBCC    
  ,Se.SubjectLine    
  ,SE.EmailBody    
  ,DisplayName='Rangam Consultants Inc.'     
  ,FEM.Email    
  ,FEM.UserName        
  ,FEM.Password    
  ,CSM.ServerName    
  ,CSM.Port    
  ,CSM.IsSMTPOrPOP3    
  ,CSM.IsSSLRequired    
  ,SC.ScheduleAuto    
FROM ScheduleJob S WITH(NOLOCK)    
 INNER JOIN ScheduleEmail SE on S.ScheduleId=SE.ScheduleId    
 INNER JOIN Schedule SC on SC.ScheduleId=SE.ScheduleId    
 LEFT JOIN FromEmailMaster FEM on fem.FromEmailID=SE.FromEmailID    
 LEFT JOIN CompanyServerMaster CSM on CSM.CompanyServerID=FEM.CompanyServerID    
WHERE SC.IsPublic=1 and SC.ScheduleName like '%SourceAbled - %'  
  
--AND JobId in (    
    
-- SELECT j.JobId    
-- FROM Schedule s WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK) ON s.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Hourly'    
--  and GetDate() between DATEADD(Hour, s.StartHour, DATEADD(minute, s.StartMin, s.StartDate)) and Coalesce(s.EndDate,'12/12/2078')     
--  and (j.LastRunTime is null or DATEDIFF(minute, j.LastRunTime, GetDate()) >= (EveryHour*60) + EveryMinute)    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK) ON s.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Daily'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > s.RepeatDays)    
--  and (s.StartHour*60) + s.StartMin = (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Weekly'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and DATEPART (weekday , GetDate()) = w.WeekDayId    
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())     
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'WeeklySkip'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and DATEPART (weekday , GetDate()) = w.WeekDayId    
--  and DATEDIFF(week, j.LastRunTime, GetDate()) >= s.RepeatWeeks --j.LastRunTime    
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) -- time    
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'WeekNumber'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and w.WeekDayId = DATEPART (weekday , GetDate())    
--  and m.MonthId = DATEPART (month , GetDate())    
--  and s.WeekOfMonth = (datepart(ww,GetDate())) + 1 - datepart(ww,dateadd(dd,-(datepart(dd,GetDate())-1),GetDate()))    
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())     
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleDay d  WITH(NOLOCK)ON d.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Monthly'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and DATEPART (month , GetDate()) = m.MonthId    
--  and (DATEPART (day , GetDate()) = d.DayId    
--   --or (d.DayId = 32 and DAY(DATEADD(d, -DAY(DATEADD(m,1,GetDate())),DATEADD(m,1,GetDate()))) = DATEPART(day ,GetDate()))    
--      )    
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())     
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day    
     
-- UNION    
     
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Once'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())     
--  and (j.LastRunTime is null) -- run once    
    
-- UNION    
    
-- SELECT j.JobId    
-- FROM Schedule s  WITH(NOLOCK)    
--  INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId    
--  INNER JOIN ScheduleDay d  WITH(NOLOCK)ON d.ScheduleId = j.ScheduleId    
-- WHERE s.ScheduleType = 'Calendar'    
--  and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078')     
--  and DATEPART (month , GetDate()) = m.MonthId    
--  and (DATEPART (day , GetDate()) = d.DayId)    
--  and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())     
--  and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0)     
    
--)    
    
    
    
 SET NOCOUNT OFF;    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

