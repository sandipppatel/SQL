
  
CREATE PROCEDURE [Usp_SC_Get_Interview_FeedbackByInterviewAndUser]  
--==============================================  
/*  
 Author  : Haresh Kyada  
 Created On : 08 SEPT 2022  
 Description : Get the feedbacl for update  
 Parameters : EXEC [dbo].[Usp_SC_Get_Interview_FeedbackByInterviewAndUser] 2289,2560,1      
*/  
--==============================================  
@InterviewID INT=0,  
@InterviewDetailID INT=0,  
@UserID INT=0  
AS  
     BEGIN  
         BEGIN TRY  
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
           SET NOCOUNT ON;  
       
     DECLARE @SPUserID INT=0  
     --SET @SPUserID  = (SELECT TOP 1 UserId FROM UserMaster WITH(NOLOCK)  WHERE UserEmail = (SELECT TOP 1 UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK)  WHERE UserId=@UserID))  
     
  
            SELECT   
    iFeed.InterviewFeedbackTxnID  
    ,iFeed.InterviewID  
    ,iFeed.InterviewRound  
    ,iFeed.InterviewFeedbackID  
    ,iFeed.AnswerText  
    ,iFeed.UserID  
    ,iFeed.CreatedDate        
   FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)  
   INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)  
    ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID  
     
   WHERE iFeed.InterviewID=@InterviewID AND iFeed.InterviewDetailID=@InterviewDetailID  
   AND ifeed.UserID=@UserID  
            SET NOCOUNT OFF;  
  END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;  
            ROLLBACK TRAN;  
        END CATCH;  
     END;

GO

