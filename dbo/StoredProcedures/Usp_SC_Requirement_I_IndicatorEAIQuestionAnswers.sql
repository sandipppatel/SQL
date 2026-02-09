
CREATE PROCEDURE[Usp_SC_Requirement_I_IndicatorEAIQuestionAnswers]  
--=============================================  
 --Author:   Vishakha Thorave  
 --Create date:  06-12-2021  
 --Description:  Inserting Survey Answers  
 --EXEC command: EXEC Usp_SC_Requirement_I_IndicatorEAIQuestionAnswers 
 --=============================================  
@dtTable TT_SC_InsertEAIIndicatorQA READONLY,  
@SurveyMemberTypeID int= 0,  
@SurveyMasterID int= 0,  
@RequirementID int = 0,
@SurveyResponseId INT=0
AS  
BEGIN  
	SET NOCOUNT ON;  
	BEGIN TRY  
	
	BEGIN TRANSACTION;   
		
		DECLARE @ReportId int=0;  
		
		
		
			IF(@SurveyResponseId=0)
				BEGIN
					INSERT INTO SurveyResponse(MemberId,SurveyMemberTypeID,SurveyMasterID,StartDateUtc, EndDateUtc)  
					VALUES(@ReportId,@SurveyMemberTypeID,@SurveyMasterID,GETUTCDATE(),GETUTCDATE())
			
					SET @SurveyResponseId =IDENT_CURRENT('SurveyResponse');  
				END
				IF(@SurveyResponseId>0)
					BEGIN
						--INSERT INTO SurveyResponseTxn(SurveyQuestionMasterId,SurveyAnswerMasterId,SurveyResponseId)  
						--SELECT q.SurveyQuestionMasterId,SurveyAnswerMasterId,@surveyResponseId   
						--FROM @dttable t   
						--INNER JOIN dbo.SurveyQuestionMaster q WITH(NOLOCK)
						--	ON q.SurveyQuestionMasterId = t.SurveyQuestionMasterId   
						
						MERGE INTO SurveyResponseTxn AS target
						USING (
							SELECT 
								t.SurveyQuestionMasterId,
								t.SurveyAnswerMasterId,
								@surveyResponseId AS SurveyResponseId
							FROM @dttable t
						) AS source
						ON target.SurveyQuestionMasterId = source.SurveyQuestionMasterId 
						   AND target.SurveyResponseId = @surveyResponseId
						WHEN MATCHED THEN 
							UPDATE SET target.SurveyAnswerMasterId = source.SurveyAnswerMasterId
						WHEN NOT MATCHED THEN 
							INSERT (SurveyQuestionMasterId, SurveyAnswerMasterId, SurveyResponseId)
							VALUES (source.SurveyQuestionMasterId, source.SurveyAnswerMasterId, source.SurveyResponseId);


						IF(@RequirementID > 0 AND NOT EXISTS (select 1 FROM RequirementSurveyTxn WITH(NOLOCK) Where RequirementID=@RequirementID ))  
							BEGIN  
								INSERT INTO [dbo].[RequirementSurveyTxn] (RequirementID,SurveyResponseId)  
								VALUES (@RequirementID,@surveyResponseId)  
							END
					END
			
     
    
                    
	COMMIT TRANSACTION;  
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

