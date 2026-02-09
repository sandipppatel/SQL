
CREATE PROCEDURE [Usp_SC_IU_InterviewMeetingRequest]    
-- =============================================    
-- Author  : Vishakha Thorave    
-- Create date : 07-July-2022    
-- Description : Insert or update Interview Meeting Request    
-- Replica     : exec Usp_SC_IU_InterviewMeetingRequest 2206,9078,3,3,1,'test'    
@InterviewID int = 0    
,@RequestedBy int = 0    
,@ApprovedBy int = 0    
,@RequestStatus  int = 0    
,@CompanyID int = 1    
,@Comment varchar(500) =  NULL    
,@InterviewResultId int = 1    
,@InterviewDetailId int = 0    
    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  DECLARE @UserID INT=@RequestedBy 
  --SELECT @UserID=UserID  FROM UserMaster WITH(NOLOCK) WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@RequestedBy)    
    
  IF(@RequestStatus = 1)    
     BEGIN    
        IF( NOT EXISTS( SELECT 1 FROM [InterviewRequestTxn]  WITH (NOLOCK)    
                WHERE @InterviewID = InterviewID))    
     BEGIN    
     INSERT INTO [dbo].[InterviewRequestTxn](    
          InterviewID,    
                         RequestedBy,    
                         RequestedDate,    
          RequestStatus,    
       CompanyID    
          )    
     VALUES    
         (    
             @InterviewID,    
       @UserID,     
          GETDATE(),    
       @RequestStatus,    
       @CompanyID    
         )    
         END         
     END    
     ELSE    
     BEGIN    
              UPDATE [dbo].[InterviewRequestTxn]    
              SET     
             [ApprovedBy] = @UserID,    
          [ApprovedDate] = Getdate(),                                              
          [RequestStatus] = @RequestStatus,    
          [Comment] = @Comment    
        WHERE       
             [InterviewID] = @InterviewID     
         
     --            UPDATE InterviewMaster    
     --            SET    
           --                     InterviewResultID = @InterviewResultId    
     --            WHERE InterviewID = @InterviewId      
    
                   UPDATE InterviewDetail    
                 SET    
                          InterviewResultID = @InterviewResultId    
                 WHERE InterviewID = @InterviewId and InterviewDetailId = @InterviewDetailId                              
       END    
  Select 1    
 END TRY     
 BEGIN CATCH    
      Select 0    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

