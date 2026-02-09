
-- =============================================
-- Author:		Aravindhan. R
-- Create date: 12-10-2021
-- Description:	Inser and Update of Training Survey QnAns
-- =============================================
CREATE PROCEDURE [Usp_SC_IU_TrainingSurveyQnTxn]
@SurveyQuestionMasterId AS INT = 0,
@CompanyId AS INT = 0,
@SortOrder AS INT = 0,
@QuestionText AS NVARCHAR(max) = '',
@SurveyInputTypeId AS INT = 0,
@SurveySectionMasterId AS INT = 0, 
@IsActive AS BIT = 0,
@IsRequired AS BIT = 0,
@CreatedByOrModifyBy  AS INT = 0 
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1 * FROM SurveyQuestionMaster SQM WITH(NOLOCK) WHERE SQM.SurveyQuestionMasterId = @SurveyQuestionMasterId)
			BEGIN
				BEGIN TRANSACTION;
					INSERT INTO [dbo].[SurveyQuestionMaster]
					   ([SurveySectionMasterId]
					   ,[CompanyId]
					   ,[SortOrder]
					   ,[QuestionText]
					   ,[SurveyInputTypeId]
					   ,[IsRequired]
					   ,[IsActive]
					   ,[CreatedBy]
					   ,[CreatedDate]
					  )			
					VALUES
					   (@SurveySectionMasterId
					   ,@CompanyId
					   , @SortOrder
					   ,RTRIM(LTRIM(@QuestionText))
					   ,@SurveyInputTypeId				  				  
					   ,@IsRequired
					   ,@IsActive
					   ,@CreatedByOrModifyBy
					   ,GETDATE()				   
					   )				   
				COMMIT TRANSACTION;
				SET @SurveyQuestionMasterId = IDENT_CURRENT('SurveyQuestionMaster');
			 END;
		ELSE
			BEGIN
				UPDATE [dbo].[SurveyQuestionMaster]
					SET 
					[SurveySectionMasterId] = @SurveySectionMasterId
					,[CompanyId] = @CompanyId
					,[SortOrder] = @SortOrder
					,[QuestionText] = RTRIM(LTRIM(@QuestionText))
					,[SurveyInputTypeId] = @SurveyInputTypeId							    				   
					,[IsRequired] = @IsRequired				   			   
					,[IsActive] = @IsActive	
					,[ModifyBy] = @CreatedByOrModifyBy
					,[ModifyDate]= GETDATE()				   
				WHERE SurveyQuestionMasterId = @SurveyQuestionMasterId
			END;
		SELECT @SurveyQuestionMasterId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

