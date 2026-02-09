
CREATE PROCEDURE [Usp_SC_JobSeeker_Get_JobAlertJobList_By_Params]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 17-10-2024
-- Description:	Get jobs by params
/*
	EXEC Usp_SC_JobSeeker_Get_JobAlertJobList_By_Params
		@PageNo = 1,
		@PageSize = 10,
		@CandidateId = 9,
		@Keyword = 'developer',
		@JobTypeID = 2,
		@RemoteOptionTypeIDs = NULL,
		@CategoryIDs = NULL,
		@CityIDs = NULL,
		@ZIPCodeIDs = NULL,
		@CountryIDs = NULL,
		@StateIDs = NULL
*/ 

-- =============================================
@PageNo INT = 1,
@PageSize INT = 10,
@CandidateId INT = 0,
@Keyword VARCHAR(100) = NULL,
@JobTypeID INT = NULL,
@RemoteOptionTypeIDs AS NVARCHAR(MAX) = NULL,
@CategoryIDs AS NVARCHAR(MAX) = NULL,
@CityIDs AS NVARCHAR(MAX) = NULL,
@ZIPCodeIDs AS NVARCHAR(MAX) = NULL,
@CountryIDs AS NVARCHAR(MAX) = NULL,
@StateIDs AS NVARCHAR(MAX) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DECLARE @FirstRecord INT;
		SET @FirstRecord = (@PageNo - 1) * @PageSize;

		DECLARE @TotalCount INT = 0;
		DECLARE @Cnt INT = 0

		CREATE TABLE #BasicSearchRequirement (
			RequirementID INT
		);
		CREATE TABLE #BasicKeywordsRequirement (
			RequirementID INT
		);

		CREATE TABLE #BasicRemoteRequirement (
			RequirementID INT
		);
		CREATE TABLE #BasicCategoryRequirement (
			RequirementID INT
		);

		CREATE TABLE #BasicCityRequirement (
			RequirementID INT
		);
		CREATE TABLE #BasicStateRequirement (
			RequirementID INT
		);
		CREATE TABLE #BasicZipcodeRequirement (
			RequirementID INT
		);
		CREATE TABLE #BasicCountryRequirement (
			RequirementID INT
		);


		INSERT INTO #BasicSearchRequirement (RequirementID)
			SELECT
				RM.RequirementID
			FROM RequirementStatusTxn CTE WITH (NOLOCK)
			INNER JOIN.RequirementMaster RM WITH (NOLOCK)
				ON RM.RequirementID = CTE.RequirementID
			INNER JOIN JobTypeMaster JTM WITH (NOLOCK)
				ON JTM.JobTypeID = RM.JobTypeID
			WHERE StatusID = 1
			AND ((ISNULL(@JobTypeID, 0) > 0
			AND RM.JobTypeID = @JobTypeID)
			OR (ISNULL(@JobTypeID, 0) = 0
			AND 1 = 1));


		IF (@Keyword IS NOT NULL
			AND @Keyword <> ''
			AND @Keyword <> '""')
		BEGIN
			INSERT INTO #BasicKeywordsRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement RR
					ON RR.RequirementID = RM.RequirementID
				INNER JOIN JobTitleMaster JT WITH (NOLOCK)
					ON JT.JobTitleID = RM.JobTitleID
				WHERE JT.JobTitleText LIKE '%' + @Keyword + '%'
		END
		ELSE
		BEGIN
			INSERT INTO #BasicKeywordsRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END

		IF (@RemoteOptionTypeIDs IS NOT NULL
			OR @RemoteOptionTypeIDs != '')
		BEGIN
			INSERT INTO #BasicRemoteRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement RR
					ON RR.RequirementID = RM.RequirementID
				WHERE RM.RemoteOptionTypeID IN (SELECT
						data
					FROM dbo.Split(@RemoteOptionTypeIDs, ','))
		END
		ELSE
		BEGIN
			INSERT INTO #BasicRemoteRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END

		IF (@CategoryIDs IS NOT NULL
			OR @CategoryIDs != '')
		BEGIN
			INSERT INTO #BasicCategoryRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #BasicSearchRequirement RR
					ON RR.RequirementID = RM.RequirementID
				WHERE RM.CategoryID IN (SELECT
						data
					FROM dbo.Split(@CategoryIDs, ','))
		END
		ELSE

		BEGIN
			INSERT INTO #BasicCategoryRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END

		IF (@CityIDs IS NOT NULL
			OR @CityIDs != '')
		BEGIN
			INSERT INTO #BasicCityRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK)
					ON RL.AddressID = AM.AddressID
				INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
					ON vw_Add.AddressID = AM.AddressID
				WHERE vw_Add.CityID IN (SELECT
						data
					FROM dbo.Split(@CityIDs, ','))
		END
		ELSE

		BEGIN
			INSERT INTO #BasicCityRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END
		IF (@StateIDs IS NOT NULL
			OR @StateIDs != '')
		BEGIN
			INSERT INTO #BasicStateRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK)
					ON RL.AddressID = AM.AddressID
				INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
					ON vw_Add.AddressID = AM.AddressID
				WHERE vw_Add.StateID IN (SELECT
						data
					FROM dbo.Split(@StateIDs, ','))
		END
		ELSE
		BEGIN
			INSERT INTO #BasicStateRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END

		IF (@CountryIDs IS NOT NULL
			OR @CountryIDs != '')
		BEGIN
			INSERT INTO #BasicCountryRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK)
					ON RL.AddressID = AM.AddressID
				INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
					ON vw_Add.AddressID = AM.AddressID
				WHERE vw_Add.CountryID IN (SELECT
						data
					FROM dbo.Split(@CountryIDs, ','))
		END
		ELSE
		BEGIN
			INSERT INTO #BasicCountryRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END
		IF (@ZIPCodeIDs IS NOT NULL
			OR @ZIPCodeIDs != '')
		BEGIN
			INSERT INTO #BasicZipcodeRequirement (RequirementID)
				SELECT
					RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK)
					ON RL.AddressID = AM.AddressID
				INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
					ON vw_Add.AddressID = AM.AddressID
				WHERE vw_Add.ZIPCodeID IN (SELECT
						data
					FROM dbo.Split(@ZIPCodeIDs, ','))
		END
		ELSE
		BEGIN
			INSERT INTO #BasicZipcodeRequirement (RequirementID)
				SELECT
					RequirementID
				FROM #BasicSearchRequirement
		END


		SELECT
			JT.JobTitleText
		   ,JTM.JobTypeText
		   ,OTM.DisplayCaption RemoteOptionType
		   ,RM.RequirementDuration
		   ,RM.RequirementID
		   ,DM.DepartmentName
		   ,CM.ClientName
		   ,vw_Add.BaseAddress AS location
		   ,RM.CreatedDate
		   ,CM.ClientID
		   ,COUNT(0) OVER () TotalCount
		   ,(SELECT TOP 1
					JobActivityDate
				FROM CandidateRequirementActivityTxn RA
				WHERE RA.CandidateID = @CandidateId
				AND RA.RequirementID = RM.RequirementID
				ORDER BY JobActivityDate DESC)
			ViewDate
		   ,TalentChannelID = 3
		FROM #BasicSearchRequirement k
		INNER JOIN #BasicKeywordsRequirement keyw
			ON keyw.RequirementID = k.RequirementID
		INNER JOIN #BasicRemoteRequirement remo
			ON remo.RequirementID = k.RequirementID
		INNER JOIN #BasicCategoryRequirement tcat
			ON tcat.RequirementID = k.RequirementID
		INNER JOIN #BasicCityRequirement c
			ON c.RequirementID = k.RequirementID
		INNER JOIN #BasicStateRequirement tstate
			ON tstate.RequirementID = k.RequirementID
		INNER JOIN #BasicZipcodeRequirement tzip
			ON tzip.RequirementID = k.RequirementID
		INNER JOIN #BasicCountryRequirement tcoun
			ON tcoun.RequirementID = k.RequirementID

		INNER JOIN RequirementMaster RM WITH (NOLOCK)
			ON k.RequirementID = RM.RequirementID
		LEFT JOIN JobTitleMaster JT WITH (NOLOCK)
			ON JT.JobTitleID = RM.JobTitleID
		LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)
			ON JTM.JobTypeID = RM.JobTypeID
		LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK)
			ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
		LEFT JOIN DepartmentMaster DM WITH (NOLOCK)
			ON DM.DepartmentID = RM.DepartmentID
		LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)
			ON CM.ClientID = RM.ClientID
		LEFT JOIN RequirementLocation RL WITH (NOLOCK)
			ON RL.RequirementID = RM.RequirementID
		LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)
			ON vw_Add.AddressID = RL.AddressID
		ORDER BY rm.RequirementID
		OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY

		DROP TABLE #BasicSearchRequirement
		DROP TABLE #BasicKeywordsRequirement
		DROP TABLE #BasicRemoteRequirement
		DROP TABLE #BasicCategoryRequirement
		DROP TABLE #BasicCityRequirement
		DROP TABLE #BasicStateRequirement
		DROP TABLE #BasicZipcodeRequirement
		DROP TABLE #BasicCountryRequirement

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

