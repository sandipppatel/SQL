


CREATE PROCEDURE [Usp_ClientPortal_DeleteSurveyWithResponse]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2024-04-10
-- Description:	Remove survey with response
-- EXEC Usp_ClientPortal_DeleteSurveyWithResponse 29
-- =============================================
@RemoveTenantMasterId AS INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		-- Check if temporary tables exist and drop them if they do
		IF OBJECT_ID('tempdb..#tmpSurveyTypeMasterIDs') IS NOT NULL
			DROP TABLE #tmpSurveyTypeMasterIDs;
		IF OBJECT_ID('tempdb..#tmpSurveyMasterIDs') IS NOT NULL
			DROP TABLE #tmpSurveyMasterIDs;
		IF OBJECT_ID('tempdb..#tmpSurveySectionMasterIDs') IS NOT NULL
			DROP TABLE #tmpSurveySectionMasterIDs;
		IF OBJECT_ID('tempdb..#tmpSurveyQuestionMasterIDs') IS NOT NULL
			DROP TABLE #tmpSurveyQuestionMasterIDs;
		IF OBJECT_ID('tempdb..#tmpSurveyAnswerMasterIDs') IS NOT NULL
			DROP TABLE #tmpSurveyAnswerMasterIDs;
		IF OBJECT_ID('tempdb..#tmpSurveyResponseIDs') IS NOT NULL
			DROP TABLE #tmpSurveyResponseIDs;
		IF OBJECT_ID('tempdb..#tmpSurveyResponseTxnIDs') IS NOT NULL
			DROP TABLE #tmpSurveyResponseTxnIDs;

		-- Create temporary tables to store dependent IDs
		CREATE TABLE #tmpSurveyTypeMasterIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveyMasterIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveySectionMasterIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveyQuestionMasterIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveyAnswerMasterIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveyResponseIDs (
			ID INT
		);
		CREATE TABLE #tmpSurveyResponseTxnIDs (
			ID INT
		);

		-- Get dependent IDs
		INSERT INTO #tmpSurveyTypeMasterIDs (ID)
			SELECT
				SurveyTypeMasterId
			FROM SurveyTypeMaster
			WHERE TenantMasterId = @RemoveTenantMasterId;

		INSERT INTO #tmpSurveyMasterIDs (ID)
			SELECT
				SurveyMasterId
			FROM SurveyMaster WITH(NOLOCK)
			WHERE SurveyTypeMasterID IN (SELECT
					ID
				FROM #tmpSurveyTypeMasterIDs);

		INSERT INTO #tmpSurveySectionMasterIDs (ID)
			SELECT
				SurveySectionMasterId
			FROM SurveySectionMaster WITH(NOLOCK)
			WHERE SurveyMasterId IN (SELECT
					ID
				FROM #tmpSurveyMasterIDs);

		INSERT INTO #tmpSurveyQuestionMasterIDs (ID)
			SELECT
				SurveyQuestionMasterId
			FROM SurveyQuestionMaster WITH(NOLOCK)
			WHERE SurveySectionMasterId IN (SELECT
					ID
				FROM #tmpSurveySectionMasterIDs);

		INSERT INTO #tmpSurveyAnswerMasterIDs (ID)
			SELECT
				SurveyAnswerMasterId
			FROM SurveyAnswerMaster WITH(NOLOCK)
			WHERE SurveyQuestionMasterId IN (SELECT
					ID
				FROM #tmpSurveyQuestionMasterIDs);

		INSERT INTO #tmpSurveyResponseIDs (ID)
			SELECT
				SurveyResponseId
			FROM SurveyResponse WITH(NOLOCK)
			WHERE SurveyMasterID IN (SELECT
					ID
				FROM #tmpSurveyMasterIDs);

		-- Delete data from tables based on dependent IDs
		DELETE FROM SurveyResponseTxn
		WHERE SurveyResponseId IN (SELECT
					ID
				FROM #tmpSurveyResponseIDs);
		DELETE FROM SurveyResponse
		WHERE SurveyMasterID IN (SELECT
					ID
				FROM #tmpSurveyMasterIDs);
		DELETE FROM SurveyAnswerMaster
		WHERE SurveyAnswerMasterId IN (SELECT
					ID
				FROM #tmpSurveyAnswerMasterIDs);
		DELETE FROM SurveyQuestionMaster
		WHERE SurveyQuestionMasterId IN (SELECT
					ID
				FROM #tmpSurveyQuestionMasterIDs);
		DELETE FROM SurveySectionMaster
		WHERE SurveySectionMasterId IN (SELECT
					ID
				FROM #tmpSurveySectionMasterIDs);
		DELETE FROM SurveyMaster
		WHERE SurveyMasterId IN (SELECT
					ID
				FROM #tmpSurveyMasterIDs);
		DELETE FROM SurveyTypeMaster
		WHERE SurveyTypeMasterId IN (SELECT
					ID
				FROM #tmpSurveyTypeMasterIDs);

		-- Drop temporary tables
		DROP TABLE #tmpSurveyTypeMasterIDs;
		DROP TABLE #tmpSurveyMasterIDs;
		DROP TABLE #tmpSurveySectionMasterIDs;
		DROP TABLE #tmpSurveyQuestionMasterIDs;
		DROP TABLE #tmpSurveyAnswerMasterIDs;
		DROP TABLE #tmpSurveyResponseIDs;
		DROP TABLE #tmpSurveyResponseTxnIDs;

		SELECT @RemoveTenantMasterId AS ID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH
END

GO

