

CREATE PROCEDURE [Usp_SC_IU_SurveyResponse]
  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 25-11-2021  
-- Description: IU Survey Response  
-- =============================================  
@SurveyResponseId AS INT = 0,  
@MemberId AS INT = 0,  
@SurveyMemberTypeID AS INT = 0,  
@SurveyMasterID AS INT = 0,  
@StartDateUtc AS DATETIME = NULL,  
@EndDateUtc AS DATETIME = NULL,  
@EventMasterId AS INT = NULL,  
@tblSurveyResponseTxnType AS TT_SC_SurveyResponseTxnType READONLY  
  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  IF NOT EXISTS (SELECT TOP 1  
     *  
    FROM SurveyResponse sr WITH (NOLOCK)  
    WHERE sr.MemberId = 0  
    AND sr.SurveyMemberTypeID = 0  
    AND sr.SurveyMasterID = 0)  
  BEGIN  
   BEGIN TRANSACTION;  
  
   DELETE FROM SurveyResponseTxn  
   WHERE SurveyResponseTxnId IN (SELECT  
      srt.SurveyResponseTxnId  
     FROM SurveyResponseTxn srt WITH(NOLOCK)  
     INNER JOIN SurveyResponse sr WITH(NOLOCK)  
      ON srt.SurveyResponseId = sr.SurveyResponseId  
     WHERE sr.MemberId = @MemberId  
     AND sr.SurveyMemberTypeID = @SurveyMemberTypeID  
     AND sr.SurveyMasterID = @SurveyMasterID);  
  
   DELETE FROM SurveyResponse  
   WHERE MemberId = @MemberId  
    AND SurveyMemberTypeID = @SurveyMemberTypeID  
    AND SurveyMasterID = @SurveyMasterID;  
  
   INSERT INTO [dbo].[SurveyResponse] ([MemberId]  
   , [SurveyMemberTypeID]  
   , [SurveyMasterID]  
   , [StartDateUtc]  
   , [EndDateUtc]  
   , [EventMasterId])  
    VALUES (@MemberId, @SurveyMemberTypeID, @SurveyMasterID, @StartDateUtc, @EndDateUtc, @EventMasterId)  
  
   SET @SurveyResponseId = IDENT_CURRENT('SurveyResponse');  
  
  
   INSERT INTO [dbo].[SurveyResponseTxn] ([SurveyResponseId]  
   , [SurveyQuestionMasterId]  
   , [SurveyAnswerMasterId]  
   , [OtherResponse])  
    SELECT  
     @SurveyResponseId  
       ,SurveyQuestionMasterId  
       ,SurveyAnswerMasterId  
       ,OtherResponse  
    FROM @tblSurveyResponseTxnType  
  
  
   COMMIT TRANSACTION;  
  END;  
  
  SELECT  
   @SurveyResponseId;  
 END TRY  
 BEGIN CATCH  
  IF @@TRANCOUNT > 0  
   ROLLBACK TRANSACTION;  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

