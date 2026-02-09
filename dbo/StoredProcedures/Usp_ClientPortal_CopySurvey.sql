

CREATE PROCEDURE [Usp_ClientPortal_CopySurvey]
-- =============================================
-- Author:		Sandip Patel
-- Create date: 24 Nov 2023
-- Description:	To create request for auto login
-- Parameters : 
/*
	EXEC Usp_ClientPortal_CopySurvey
	 @TenantIdFrom  = 10 ,
	 @TenantIdTo = 23 ,
	 @ReplacementKeywordFrom = 'Pfizer' ,
	 @ReplacementKeywordTo  = 'Elevance Health' 
 */
-- =============================================
@TenantIdFrom AS INT = 10,
@TenantIdTo AS INT = 23,
@ReplacementKeywordFrom AS VARCHAR(500) = 'Pfizer',
@ReplacementKeywordTo AS VARCHAR(500) = 'Elevance Health'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	BEGIN TRY
		SET NOCOUNT ON;


		IF OBJECT_ID('Tempdb..#tmpSurveyTypeMaster') IS NOT NULL
		BEGIN
			DROP TABLE #tmpSurveyTypeMaster
		END

		CREATE TABLE #tmpSurveyTypeMaster (
			NewSurveyTypeMasterId INT
		   ,OldSurveyTypeMasterId INT
		   ,NewTenantMasterId INT
		   ,OldTenantMasterId INT
		)
		DECLARE @MaxSTMID INT = 0
		SELECT
			@MaxSTMID = MAX(SurveyTypeMasterId)
		FROM SurveyTypeMaster WITH (NOLOCK);

		INSERT INTO #tmpSurveyTypeMaster (NewSurveyTypeMasterId, OldSurveyTypeMasterId, NewTenantMasterId, OldTenantMasterId)
			SELECT
				ROW_NUMBER() OVER (ORDER BY SurveyTypeMasterId) + @MaxSTMID
			   ,SurveyTypeMasterId
			   ,@TenantIdTo NewTenantMasterId
			   ,TenantMasterId
			FROM SurveyTypeMaster WITH (NOLOCK)
			WHERE TenantMasterId = @TenantIdFrom;

		SET IDENTITY_INSERT SurveyTypeMaster ON

		INSERT INTO SurveyTypeMaster (SurveyTypeMasterId
		, TenantMasterId
		, CompanyId
		, SurveyTypeName
		, IsActive
		, CreatedBy
		, CreatedDate
		, ModifyBy
		, ModifyDate)

			SELECT
				NewSurveyTypeMasterId
			   ,NewTenantMasterId
			   ,CompanyId
			   ,REPLACE(SurveyTypeName, @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,IsActive
			   ,CreatedBy
			   ,CreatedDate
			   ,ModifyBy
			   ,ModifyDate
			FROM SurveyTypeMaster ST WITH (NOLOCK)
			INNER JOIN #tmpSurveyTypeMaster tST
				ON ST.SurveyTypeMasterId = tST.OldSurveyTypeMasterId



		SET IDENTITY_INSERT SurveyTypeMaster OFF

		----------------------------------------------------------------SurveyMasterId
		DECLARE @MaxSMID INT = 0
		SELECT
			@MaxSMID = MAX(SurveyMasterId)
		FROM SurveyMaster WITH (NOLOCK);
		--select  top 1 * from SurveyMaster WITH(NOLOCK) order by 1  desc;



		IF OBJECT_ID('Tempdb..#tmpSurveyMaster') IS NOT NULL
		BEGIN
			DROP TABLE #tmpSurveyMaster
		END

		CREATE TABLE #tmpSurveyMaster (
			NewSurveyMasterId INT
		   ,OldSurveyMasterId INT
		   ,NewSurveyTypeMasterId INT
		)



		INSERT INTO #tmpSurveyMaster (NewSurveyMasterId, OldSurveyMasterId, NewSurveyTypeMasterId)
			SELECT
				ROW_NUMBER() OVER (ORDER BY SM.SurveyMasterId) + @MaxSMID
			   ,SM.SurveyMasterId
			   ,t.NewSurveyTypeMasterId
			FROM SurveyMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyTypeMaster t
				ON SM.SurveyTypeMasterId = t.OldSurveyTypeMasterId


		SET IDENTITY_INSERT SurveyMaster ON
		INSERT INTO SurveyMaster (SurveyMasterId
		, [Name]
		, [Description]
		, IsActive
		, CreatedBy
		, CreatedDate
		, CompanyId
		, SurveyTypeMasterId
		, ModifydBy
		, ModifyDate)
			SELECT
				t.NewSurveyMasterId
			   ,REPLACE([Name], @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,REPLACE([Description], @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,IsActive
			   ,CreatedBy
			   ,CreatedDate
			   ,CompanyId
			   ,t.NewSurveyTypeMasterId
			   ,ModifydBy
			   ,ModifyDate
			FROM SurveyMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyMaster t
				ON SM.SurveyMasterId = t.OldSurveyMasterId

		SET IDENTITY_INSERT SurveyMaster OFF



		------------------------------------------------------------------select * from SurveySectionMaster WITH(NOLOCK) ;
		DECLARE @MaxSSMID INT = 0
		SELECT
			@MaxSSMID = MAX(SurveySectionMasterId)
		FROM SurveySectionMaster WITH (NOLOCK);
		--select  top 1 * from SurveySectionMaster WITH(NOLOCK) order by 1  desc;

		IF OBJECT_ID('Tempdb..#tmpSurveySectionMaster') IS NOT NULL
		BEGIN
			DROP TABLE #tmpSurveySectionMaster
		END

		CREATE TABLE #tmpSurveySectionMaster (
			NewSurveySectionMasterId INT
		   ,OldSurveySectionMasterId INT
		   ,NewSurveyMasterId INT
		)



		INSERT INTO #tmpSurveySectionMaster (NewSurveySectionMasterId, OldSurveySectionMasterId, NewSurveyMasterId)
			SELECT
				ROW_NUMBER() OVER (ORDER BY SM.SurveySectionMasterId) + @MaxSSMID
			   ,SM.SurveySectionMasterId
			   ,t.NewSurveyMasterId
			FROM SurveySectionMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyMaster t
				ON SM.SurveyMasterId = t.OldSurveyMasterId


		SET IDENTITY_INSERT SurveySectionMaster ON
		INSERT INTO SurveySectionMaster (SurveySectionMasterId
		, SurveyMasterID
		, CompanyId
		, SectionName
		, IsActive
		, SortOrder
		, IsPaid
		, ImagePath
		, CreatedBy
		, CreatedDate
		, ModifyBy
		, ModifyDate)
			SELECT
				t.NewSurveySectionMasterId
			   ,t.NewSurveyMasterId
			   ,CompanyId
			   ,REPLACE(SectionName, @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,IsActive
			   ,SortOrder
			   ,IsPaid
			   ,ImagePath
			   ,CreatedBy
			   ,GETDATE()
			   ,ModifyBy
			   ,ModifyDate
			FROM SurveySectionMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveySectionMaster t
				ON SM.SurveySectionMasterId = t.OldSurveySectionMasterId

		SET IDENTITY_INSERT SurveySectionMaster OFF



		------------------------------------------------------------------select * from SurveyQuestionMaster WITH(NOLOCK) ;
		DECLARE @MaxSQID INT = 0
		SELECT
			@MaxSQID = MAX(SurveyQuestionMasterId)
		FROM SurveyQuestionMaster WITH (NOLOCK);
		--select  top 1 * from SurveyQuestionMaster WITH(NOLOCK) order by 1  desc;

		IF OBJECT_ID('Tempdb..#tmpSurveyQuestionMaster') IS NOT NULL
		BEGIN
			DROP TABLE #tmpSurveyQuestionMaster
		END

		CREATE TABLE #tmpSurveyQuestionMaster (
			NewSurveyQuestionMasterId INT
		   ,OldSurveyQuestionMasterId INT
		   ,NewSurveySectionMasterId INT
		)



		INSERT INTO #tmpSurveyQuestionMaster (NewSurveyQuestionMasterId, OldSurveyQuestionMasterId, NewSurveySectionMasterId)
			SELECT
				ROW_NUMBER() OVER (ORDER BY SM.SurveyQuestionMasterId) + @MaxSQID
			   ,SM.SurveyQuestionMasterId
			   ,t.NewSurveySectionMasterId
			FROM SurveyQuestionMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveySectionMaster t
				ON SM.SurveySectionMasterId = t.OldSurveySectionMasterId


		SET IDENTITY_INSERT SurveyQuestionMaster ON
		INSERT INTO SurveyQuestionMaster (SurveyQuestionMasterId
		, SurveySectionMasterId
		, CompanyId
		, SortOrder
		, QuestionText
		, SurveyInputTypeId
		, IsRequired
		, IsActive
		, CreatedBy
		, CreatedDate
		, ModifyBy
		, ModifyDate)
			SELECT
				t.NewSurveyQuestionMasterId
			   ,t.NewSurveySectionMasterId
			   ,CompanyId
			   ,SortOrder
			   ,REPLACE(QuestionText, @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,SurveyInputTypeId
			   ,IsRequired
			   ,IsActive
			   ,CreatedBy
			   ,GETDATE()
			   ,ModifyBy
			   ,ModifyDate
			FROM SurveyQuestionMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyQuestionMaster t
				ON SM.SurveyQuestionMasterId = t.OldSurveyQuestionMasterId

		SET IDENTITY_INSERT SurveyQuestionMaster OFF





		------------------------------------------------------------------select * from SurveyAnswerMaster WITH(NOLOCK) ;
		DECLARE @MaxSAID INT = 0
		SELECT
			@MaxSAID = MAX(SurveyAnswerMasterId)
		FROM SurveyAnswerMaster WITH (NOLOCK);
		--select  top 1 * from SurveyAnswerMaster WITH(NOLOCK) order by 1  desc;

		IF OBJECT_ID('Tempdb..#tmpSurveyAnswerMaster') IS NOT NULL
		BEGIN
			DROP TABLE #tmpSurveyAnswerMaster
		END

		CREATE TABLE #tmpSurveyAnswerMaster (
			NewSurveyAnswerMasterId INT
		   ,OldSurveyAnswerMasterId INT
		   ,NewSurveyQuestionMasterId INT
		)



		INSERT INTO #tmpSurveyAnswerMaster (NewSurveyAnswerMasterId, OldSurveyAnswerMasterId, NewSurveyQuestionMasterId)
			SELECT
				ROW_NUMBER() OVER (ORDER BY SM.SurveyAnswerMasterId) + @MaxSAID
			   ,SM.SurveyAnswerMasterId
			   ,t.NewSurveyQuestionMasterId
			FROM SurveyAnswerMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyQuestionMaster t
				ON SM.SurveyQuestionMasterId = t.OldSurveyQuestionMasterId


		SET IDENTITY_INSERT SurveyAnswerMaster ON
		INSERT INTO SurveyAnswerMaster (SurveyAnswerMasterId
		, SurveyQuestionMasterId
		, CompanyId
		, AnswerText
		, Legend
		, IsAdditionalInput
		, IsActive
		, CreatedBy
		, CreatedDate
		, ModifyBy
		, ModifyDate)
			SELECT
				t.NewSurveyAnswerMasterId
			   ,t.NewSurveyQuestionMasterId
			   ,CompanyId
			   ,REPLACE(AnswerText, @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,REPLACE(Legend, @ReplacementKeywordFrom, @ReplacementKeywordTo)
			   ,IsAdditionalInput
			   ,IsActive
			   ,CreatedBy
			   ,GETDATE()
			   ,ModifyBy
			   ,ModifyDate
			FROM SurveyAnswerMaster SM WITH (NOLOCK)
			INNER JOIN #tmpSurveyAnswerMaster t
				ON SM.SurveyAnswerMasterId = t.OldSurveyAnswerMasterId

		SET IDENTITY_INSERT SurveyAnswerMaster OFF
		 

		DROP TABLE #tmpSurveyTypeMaster
		DROP TABLE #tmpSurveyMaster
		DROP TABLE #tmpSurveySectionMaster
		DROP TABLE #tmpSurveyQuestionMaster
		DROP TABLE #tmpSurveyAnswerMaster

		SELECT @TenantIdTo;
		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH
END

GO

