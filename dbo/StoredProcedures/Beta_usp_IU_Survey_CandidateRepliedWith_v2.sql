    
    
 CREATE  PROCEDURE [dbo].[Beta_usp_IU_Survey_CandidateRepliedWith_v2]    
-- =============================================    
-- Author  : ravisha joshi    
-- Create date : 15 Jan 2024    
-- Description : Insert or update survey from candidate replied  individual     
-- Parameters : Exec [Beta_usp_IU_Survey_CandidateRepliedWith_V2] .................    
-- Added [CaseMasterID] for Insert --This is was done for RangamCares Survey    
-- =============================================    
--S.NO   Name    Date    Desc  
--1   Srishti Gaur  04-July-2025  Added Update statement in surveyresponse and surveyresponsetxn  
--2   Shilpa kulkarni  11-Nov-2025  Added Missing Insert statement for table CandidateSurveyCaseMasterTxn

-- =============================================    
@CaseMasterID INT=0,    
@SurveyResponseId AS INT = 0,    
@MemberId AS INT = 0,    
@SurveyMemberTypeID AS INT = 0,    
@SurveyMasterID AS INT = 0,    
@StartDateUtc AS DATETIME = NULL,    
@EndDateUtc AS DATETIME = NULL,    
@EventMasterId AS INT = NULL,    
@SelectionID AS INT = NULL,     
@CandidateRepliedWith CandidateRepliedWithType READONLY    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  ---BEGIN TRANSACTION    
   IF NOT EXISTS (select 1 from SurveyResponse sr with(nolock)     
     inner join surveyselectiontxn sst with(nolock) on sr.SurveyResponseId = sst.SurveyResponseId    
     where sr.SurveyMasterID = @SurveyMasterID and sst.SelectionID = @SelectionID and sr.MemberId = @MemberId)    
  BEGIN    
       
   INSERT INTO [dbo].[SurveyResponse]    
          ([MemberId]    
          ,[SurveyMemberTypeID]    
          ,[SurveyMasterID]    
          ,[StartDateUtc]    
          ,[EndDateUtc]    
          ,[EventMasterId])    
    VALUES    
          (@MemberId    
          ,@SurveyMemberTypeID    
          ,@SurveyMasterID    
          ,@StartDateUtc    
          ,@EndDateUtc    
          ,@EventMasterId)       
      
   SET @SurveyResponseId = IDENT_CURRENT('SurveyResponse');    
    
    
   INSERT INTO [dbo].[SurveyResponseTxn]    
      ([SurveyResponseId]    
      ,[SurveyQuestionMasterId]    
      ,[SurveyAnswerMasterId]    
      ,[OtherResponse])        
    SELECT    
    @SurveyResponseId    
      ,SurveyQuestionId    
      ,SurveyOfferedAnswerID    
      ,RepliedWithOtherText    
   FROM @CandidateRepliedWith    
       
   IF ((@SelectionID IS NULL OR @SelectionID = '') AND (@CaseMasterID  IS NOT NULL AND @CaseMasterID <> ''))    
   BEGIN    
    SET @SelectionID = (SELECT S.SelectionID FROM  Selection AS S WITH(NOLOCK)    
           INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID    
           INNER JOIN OfferAcceptedTXN AS OATxn WITH(NOLOCK) ON MS.MultipleSelectionID = OATxn.MultipleSelectionID    
           LEFT JOIN EmploymentOfferAcceptedTXN AS EOATxn WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID    
            LEFT JOIN RCCaseMaster RCC WITH(NOLOCK) ON EOATxn.EmploymentOATXNID=RCC.EmploymentOATXNID    
            WHERE RCC.CaseMasterID = @CaseMasterID AND S.CandidateID = @MemberId);    
        
   END    
    
   IF (@SelectionID IS NOT NULL AND @SelectionID <> 0)    
   BEGIN    
    INSERT INTO [dbo].[SurveySelectionTxn]    
         ([SelectionID]    
         ,[SurveyResponseId])    
      VALUES    
         (@SelectionID    
         ,@SurveyResponseId)    
    
   END       
    
   IF EXISTS (SELECT 1 FROM SurveyMemberType WITH(NOLOCK) WHERE  SurveyMemberTypeName = 'Candidate' and SurveyMemberTypeID = @SurveyMemberTypeID )    
   BEGIN    
    INSERT INTO [dbo].[CandidateSurveyTxn]    
        ([CandidateID]    
        ,[SurveyResponseId]    
        ,[EAI]    
        ,[ScoreDate])    
     VALUES    
        (@MemberId    
        ,@SurveyResponseId    
        ,NULL    
        ,NULL)    
    
    DECLARE @CandidateSurveyTxnID INT = IDENT_CURRENT('CandidateSurveyTxn');    
    --  Added Insert script missing for below table 11  nov 2025
    INSERT INTO [dbo].[CandidateSurveyCaseMasterTxn]  
         ([CandidateSurveyTxnID]  
         ,[UserID]  
         ,[CaseMasterID]  
         ,[ISSurveyType])  
      SELECT TOP 1  
         @CandidateSurveyTxnID  
         ,UserID  
         ,@CaseMasterID  
         ,ISSurveyType  
      FROM @CandidateRepliedWith  
         ---------------------------------------
          
   END    
  END      
  ELSE  
  BEGIN  
      
    SET @SurveyResponseId = (  
        SELECT sr.SurveyResponseId   
        FROM SurveyResponse sr   
        INNER JOIN SurveySelectionTxn sst ON sr.SurveyResponseId = sst.SurveyResponseId  
 WHERE sr.SurveyMasterID = @SurveyMasterID   
          AND sst.SelectionID = @SelectionID   
          AND sr.MemberId = @MemberId  
    );  
  
    UPDATE SurveyResponse  
    SET StartDateUtc = @StartDateUtc,  
        EndDateUtc = @EndDateUtc,  
        EventMasterId = @EventMasterId  
    WHERE SurveyResponseId = @SurveyResponseId;  
  
    DELETE FROM SurveyResponseTxn WHERE SurveyResponseId = @SurveyResponseId;  
  
    INSERT INTO SurveyResponseTxn ([SurveyResponseId], [SurveyQuestionMasterId], [SurveyAnswerMasterId], [OtherResponse])  
    SELECT @SurveyResponseId, SurveyQuestionId, SurveyOfferedAnswerID, RepliedWithOtherText   
    FROM @CandidateRepliedWith;  
  
  
END  
    
   Select top 1 ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName From CandidateMaster CM WITH(NOLOCK)    
   Inner Join @CandidateRepliedWith CRW ON CRW.CandidateID = CM.CandidateID    
  --COMMIT TRANSACTION    
 END TRY    
 BEGIN CATCH    
  --IF @@ERROR <> 0    
  -- ROLLBACK TRANSACTION    
   EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

