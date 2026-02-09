 CREATE PROCEDURE [Usp_Service_I_EventsMeetingSentDetails]            
/*            
Author  : Ravisha             
Created ON. : 25 Jan 2025            
Description : Get all the events from the EventsCalender to send outlook meeting request         
Parameter : EXec [[Usp_Service_I_EventsMeetingSentDetails]]             
*/          
@EventsCalendarID INT = 0,      
@SentTo nvarchar(500) = NULL,      
@SelectionID INT = NULL ,      
@ISSend bit = NULL ,    
@Comment nvarchar(MAX) = NULL    
AS            
BEGIN            
 BEGIN TRY            
       
  IF (@EventsCalendarID IS NOT NULL AND @EventsCalendarID <> 0)      
  BEGIN      
   INSERT INTO [dbo].[EventOutlookMeetingRequestTxn]      
     ([EventsCalendarID]      
     ,[SentTo]      
     ,[SelectionID]      
     ,[SentDate]      
     ,[ISSend]    
     ,[Comment])      
  VALUES      
     (@EventsCalendarID      
     ,@SentTo      
     ,@SelectionID       
     ,GETDATE()      
     ,@ISSend    
     ,@Comment)      
      
  SELECT 1;      
  END      
           
  SET NOCOUNT OFF            
 END TRY            
            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

