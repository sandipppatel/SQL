
CREATE PROCEDURE [Beta_usp_IU_UserRepliedWith_V2]
-- =============================================
-- Author		: Ravisha Joshi
-- Create date	: 18 Jan 2024
-- Description	: Insert or update user survey for individual 
-- =============================================
@CompanyID TINYINT=NULL
,@SurveyMasterID INT = NULL
,@SurveyMemberTypeID INT = NULL
,@UserRepliedWith UserRepliedWithType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		BEGIN TRANSACTION
		declare @MemberID INT 
		SET @MemberID = (SELECT top 1 UserID FROM @UserRepliedWith)

		IF  EXISTS (SELECT 1 FROM @UserRepliedWith)
			BEGIN
				--INSERT INTO [dbo].[UserRepliedWith]
				--	([UserID]
				--	,UserSurveyQuestionID
				--	,UserSurveyOfferedAnswerID
				--	,ReviewPeriodID
				--	,CompanyID
				--	)
				--SELECT UserID
				--	,UserSurveyQuestionID
				--	,UserSurveyOfferedAnswerID
				--	,ReviewPeriodID				   
				--	,@CompanyID
				--FROM @UserRepliedWith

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
			       ,GETDATE()
			       ,GETDATE()
			       ,NULL)			
			
			DECLARE @SurveyResponseId INT;
			SET @SurveyResponseId = IDENT_CURRENT('SurveyResponse');
			
			INSERT INTO [dbo].[SurveyResponseTxn]
			   ([SurveyResponseId]
			   ,[SurveyQuestionMasterId]
			   ,[SurveyAnswerMasterId]
			   ,[OtherResponse])			 
			 SELECT
				@SurveyResponseId
			   ,UserSurveyQuestionID
			   ,UserSurveyOfferedAnswerID
			   ,NULL
			FROM @UserRepliedWith

			INSERT INTO [dbo].UserSurveyTxn(
				SurveyResponseId
				,ReviewPeriodID
				,CompanyID)
			SELECT 
				@SurveyResponseId
				,ReviewPeriodID
				,@CompanyID
			FROM @UserRepliedWith
				
			END
		COMMIT TRANSACTION
		SELECT 1
	END TRY
	BEGIN CATCH
		IF @@ERROR <> 0
			ROLLBACK TRANSACTION
			EXEC dbo.Usperrorhandling
			SELECT 0
	END CATCH;
END

GO

