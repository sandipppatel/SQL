
CREATE PROCEDURE [Usp_SC_Candidate_I_IndicatorEAIQuestionAnswers]  
--=============================================  
 --Author:   Vishakha Thorave  
 --Create date:  06-12-2021  
 --Description:  Inserting Survey Answers  
 --EXEC command: EXEC Usp_SC_I_IndicatorEAIQuestionAnswers '','Vishakha Thorave','vishakhathorave@rangam.com','98765445669',5,6,0  
 --=============================================  
@dtTable TT_SC_InsertEAIIndicatorQA READONLY,    
@SurveyMemberTypeID int= 0,  
@SurveyMasterID int= 0,  
@CandidateID int = 0  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
 DECLARE @surveyResponseId int;  
 DECLARE @ReportId int = 0;  

  
   INSERT INTO [dbo].[SurveyResponse]   
       (MemberId,  
     SurveyMemberTypeID,  
     SurveyMasterID,  
     StartDateUtc,  
     EndDateUtc)  
    VALUES(@ReportId ,  
     @SurveyMemberTypeID,   
     @SurveyMasterID ,  
     GETUTCDATE(),GETUTCDATE())  
    
   SELECT @surveyResponseId =IDENT_CURRENT('SurveyResponse');     
          
   INSERT INTO [dbo].[SurveyResponseTxn]   
               (SurveyQuestionMasterId,  
                SurveyAnswerMasterId,  
                SurveyResponseId)  
     (SELECT q.[SurveyQuestionMasterId],  
          [SurveyAnswerMasterId],  
       @surveyResponseId   
       FROM @dttable t   
     INNER JOIN dbo.SurveyQuestionMaster q with(nolock) on q.SurveyQuestionMasterId = t.[SurveyQuestionMasterId])   
             
   IF(@CandidateID > 0)  
    BEGIN  
     INSERT INTO [dbo].[CandidateSurveyTxn] (CandidateID,SurveyResponseId)  
     VALUES (@CandidateID,@surveyResponseId)  
    END    
                     
 SELECT @ReportId as ReportId,@surveyResponseId as ResponseId;  
    END TRY  
 BEGIN CATCH   
     IF @@TRANCOUNT > 0  
         ROLLBACK TRANSACTION;  
     EXEC uspErrorHandling;   
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

