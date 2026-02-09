CREATE PROCEDURE [Usp_Service_EventsCalendarDetails]                    
/*                    
Author  : Ravisha                     
Created ON. : 25 Jan 2025                    
Description : Get all the events from the EventsCalender to send outlook meeting request                 
Parameter : EXec [Usp_Service_EventsCalendarDetails]                     
*/                    
AS                    
BEGIN                    
 BEGIN TRY                    
                      
  SET NOCOUNT ON                    
                    
                    
 -- Create a temporary table with only EventCalenderID column             
 CREATE TABLE #TempEventCalendar              
 (   EventsCalendarID INT  );              
      
  
-- Insert values from EventsCalendar excluding those where the latest entry in EventOutlookMeetingRequestTxn has IsSend = 1  
WITH LatestEntries AS (      
SELECT         
EventsCalendarID,         
IsSend,          
ROW_NUMBER() OVER (PARTITION BY EventsCalendarID ORDER BY EventOutlookMeetingRequestID DESC) AS rn       
FROM EventOutlookMeetingRequestTxn WITH (NOLOCK) )   


INSERT INTO #TempEventCalendar (EventsCalendarID) 
SELECT EC.EventsCalendarID      
FROM EventsCalendar EC WITH (NOLOCK)   WHERE EventsCalendarID NOT IN (      
-- Select EventsCalendarID where the latest entry has IsSend = 1      
SELECT EventsCalendarID     
FROM LatestEntries   
WHERE rn = 1 AND IsSend = 1 );  
    
-- Delete records from #TempEventCalendar based on the given condition
DELETE temp 
FROM #TempEventCalendar temp 
INNER JOIN EventsFollowUp ef ON temp.EventsCalendarID = ef.EventsCalendarID 
WHERE SelectionID IN (
    SELECT SelectionID FROM EventOutlookMeetingRequestTxn 
    WHERE ISSend = 1 AND SelectionID = ef.SelectionID
);


     SELECT              
    EC.EventsCalendarID,               
    EC.Subject,               
    EC.Description AS originaldesc,              
    -- Modify Description to add ' US EST' after AM/PM  
    CASE    
        WHEN PATINDEX('%[0-9]AM%', EC.Description) > 0 THEN  
            STUFF(EC.Description, PATINDEX('%[0-9]AM%', EC.Description) + 3, 0, ' US EST')  
        WHEN PATINDEX('%[0-9]PM%', EC.Description) > 0 THEN  
            STUFF(EC.Description, PATINDEX('%[0-9]PM%', EC.Description) + 3, 0, ' US EST')  
        ELSE EC.Description  
    END AS Description,  
    EventStartDate = FORMAT(DATEADD(day                
                    ,DATEDIFF(day, 0, StartDate)                
                    ,CAST(StartTime AS DATETIME))                
     , 'MM/dd/yyyy hh:mm tt'),               
    EventEndDate = FORMAT(DATEADD(day                
                    ,DATEDIFF(day, 0, EndDate)                
                    ,CAST(EndTime as  DATETIME))                
     , 'MM/dd/yyyy hh:mm tt')  ,               
  EC.StartTime,               
    EC.EndTime,               
    EF.SelectionID,              
 RUT.AccountManager,              
 AMUM.UserEmail  ,        
  IM.InterviewDateTime AS StartDate        
 ,DATEADD(MINUTE, 15, IM.InterviewDateTime) AS EndDate     
 ,AMUM.UserEmail + ';' + SDMUM.UserEmail as [attendees]  
 FROM               
  EventsCalendar EC WITH(NOLOCK)              
 LEFT JOIN               
  EventsFollowUp EF WITH(NOLOCK) ON EC.EventsCalendarID = EF.EventsCalendarID              
 LEFT JOIN               
  Selection S WITH(NOLOCK) ON S.SelectionID = EF.SelectionID             
  LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON  ef.SelectionID = MS.SelectionID           
   LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID        
  LEFT join InterviewMaster IM WITH (NOLOCK)  on iTxn.InterviewID = IM.InterviewID         
 LEFT JOIN               
  RequirementUserTxn RUT WITH(NOLOCK) ON S.RequirementID = RUT.RequirementID              
 LEFT JOIN               
  UserMaster AMUM WITH(NOLOCK) ON AMUM.UserID = RUT.AccountManager      
  LEFT JOIN               
  UserMaster SDMUM WITH(NOLOCK) ON SDMUM.UserID = RUT.SDMID      
 WHERE IM.InterviewDateTime IS NOT NULL AND             
     ((CAST(IM.InterviewDateTime AS Date) > CAST(GETDATE() AS DATE)) OR  (CAST(IM.InterviewDateTime AS DATE) = CAST(GETDATE() AS DATE) AND CAST(IM.InterviewDateTime AS TIME) > CAST(GETDATE() AS TIME))  )            
   AND EC.EventsCalendarID  IN (SELECT EventsCalendarID FROM #TempEventCalendar)               
   AND Subject = 'Interview Reminder'       
 ORDER BY               
  1 desc              
                   
  DROP TABLE IF EXISTS #TempEventCalendar;   
  
  SET NOCOUNT OFF                    
 END TRY                    
                    
 BEGIN CATCH                    
  EXEC uspErrorHandling                 
 DROP TABLE IF EXISTS #TempEventCalendar;              
 END CATCH;                    
END

GO

