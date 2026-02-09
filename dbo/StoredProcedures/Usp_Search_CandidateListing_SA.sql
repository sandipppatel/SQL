
CREATE PROCEDURE [Usp_Search_CandidateListing_SA]
/*  
Author  : Sandip patel  
Updated On : 19/08/2015  
Description : Advance Search for Candidate details...............  
Parameters :   
Exec [dbo].[Usp_Search_CandidateListing_SA]  
     @PageNo = 1,  
     @PageSize = 50,  
     @SearchString = '""',  
     @ZipCode = '',  
     @Miles  = 0,  
     @ResumePostedStart = null,  
     @ResumePostedEnd =NULL,  
     @IsHotList = 0,  
     @IsRecentlySub = 0,  
     @IsRAR     = 0           
     ,@OrderBy   = 'CandidateID'        
     ,@SortBy    = 1  
     ,@StateIDs  = ''           
     ,@CandidateFlagStatus = 0  
     ,@CompanyID         =0  
     ,@IsParentCompany    = 0  
     ,@CountryID          =1  
     ,@StateID            =0  
     ,@CityID             =0  
     ,@UserID             =9397  
     ,@ExcludeSATeam      =NULL  
     ,@HasResume          =-1  
     ,@CandidateTypeId    =0  
  
*********************************************************************************  
** Change History  
*********************************************************************************  
** CR   Date         Author    Description (Why this change)  
** --   --------    -------    ------------------------------------  
** 1    3 may 2022  Vaibhavi Raval  removed phone number format : CAB 7883  
** 2   11 may 2022  Vaibhavi Raval  added output column : InActive to check if candidate has this flag or not : CAB 7926  
** 3   13/05/2022  Brajesh    Select column OtherNotes CAB 7937  
** 4   19/05/2022   Nevish    Country based candidate search issue solving  
** 5   30/05/2022   Nevish    HiringManager role check if we get HiringManager user  
** 6   22/06/2022 Brijesh,    CAB 8058 submission history count mis-match related  
** 7   30/06/2022 Brijesh,    CAB 8091 (Duplicate Category Showing on candidate List related bug fixed  
** 8   29/09/2022 Nevish,    for submission resume filter shows  
** 9   09/11/2022 Ravisha,    CAB 8539 to search keywords in Candidate category and recruiter notes  
**10   09/11/2022 Ravisha,    CAB 8564 correct the search based on JobCoachID  
**11   24 May 2023  Subathra            Add JobSearchStatus wise filter  
**12   18 Aug 2023 Kunal      Missing Candidate Request From Chalsie -- Request by Vaibhavi  
**13   11 Jul 2023 Brijesh      Added assigned hiringmanager on requirements condition  
**14   11 Sep 2023 Brijesh      CAB 9849 (changes for Candidate visibility feature)  
**15   20 Sep 2023 Ravisha      CAB 9942 (changes for showing Support Provider details)  
--16.  03-Oct-2023  Brijesh         CAB 9849 - changed checkcompanyrestriction function param  
--17.  03-Apr-2024  Brijesh         CAB 10351 - added case for logintype selection  
******************************************************************************/
--DECLARE   
@PageNo INT = 1,
@PageSize INT = 20,
@SearchString VARCHAR(8000) = '""',
@ZipCode CHAR(11) = '',
@Miles INT = 0,
@ResumePostedStart DATETIME = NULL, ------'01/01/2023',  
@ResumePostedEnd DATETIME = NULL,  -----'03/31/2023',  
@IsHotList BIT = 0,
@IsRecentlySub BIT = 0,
@IsRAR BIT = 0,
@OrderBy VARCHAR(50) = 'CreatedDate',
@SortBy VARCHAR(5) = 'DESC',
@StateIDs VARCHAR(50) = '',
@CandidateFlagStatus INT = 0,
@CompanyID INT = 0,
@IsParentCompany BIT = 0,
@CountryID INT = 1,
@StateID INT = 0,
@CityID INT = 0,
@UserID INT = 0,
@ExcludeSATeam INT = 0,
@HasResume INT = -1,
@CandidateTypeId INT = 0,
@CandidateSourceMasterID INT = 0,
@CandidateSourceTxnID INT = 0,
@ClientID INT = 0,
@JobCoachID INT = 0,
@LoginTypeID INT = 0,
@JobSearchPriorityID INT = 0,     -- Added by Subathra On May 24 2023 for JobSearchStatus wise filter  
@ProviderID INT = 0
AS
BEGIN
	BEGIN TRY

		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		SET NOCOUNT ON;

		IF @SearchString IS NULL
			OR @SearchString = ''
		BEGIN
			SET @SearchString = '""';
		END;
		ELSE
		BEGIN
			SET @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString);
		END;
		DECLARE @RID INT = 0
			   ,@CompID INT = 0;
		DECLARE @FirstRec INT
			   ,@cmd VARCHAR(MAX)
			   ,@IsKellyUser BIT = 0
			   ,@KellyUserID INT = 6300
			   ,@RoleID INT = 0
			   ,@CompanyUserTypeID INT = 0;
		SELECT
			@FirstRec = (@PageNo - 1) * @PageSize;

		-- Start: Temporarily adding to restrict UCLA Candidates from displaying to non NON-UCLA users  
		DECLARE @UclaCompanyID INT = 0
			   ,@UserCompanyID INT = 0;
		SET @UclaCompanyID = ISNULL((SELECT
				CompanyID
			FROM vw_UclaCompanyID WITH (NOLOCK))
		, 0);
		SET @UserCompanyID = (ISNULL((SELECT
				CompanyID
			FROM UserMaster WITH (NOLOCK)
			WHERE UserID = @UserID)
		, 0));
		-- End: Temporarily adding to restrict UCLA Candidates from displaying to non NON-UCLA users  

		DECLARE @IsVeteran BIT = 0
			   ,@IsSDate BIT = 1
			   ,@IsRCI BIT = 0;

		IF EXISTS (SELECT
					1
				FROM ClientUserTxn CUT1 WITH (NOLOCK)
				WHERE CUT1.UserID = @UserID)
		BEGIN
			--SET @RoleID =  --Changed by Nevish for Role based access  
			--(  
			--    SELECT TOP 1 UM1.RoleID  
			--    FROM ClientUserTxn CUT1 WITH (NOLOCK)  
			--         INNER JOIN UserMaster UM1 WITH (NOLOCK) ON UM1.UserID = CUT1.UserID  
			--    WHERE CUT1.UserID = @UserID  
			--);  
			SELECT TOP 1
				@RoleID = UM1.RoleID
			   ,@CompanyUserTypeID = ISNULL(RM.CompanyUserTypeID, 0) --Changed by Nevish for Role based access  
			FROM ClientUserTxn CUT1 WITH (NOLOCK)
			INNER JOIN UserMaster UM1 WITH (NOLOCK)
				ON UM1.UserID = CUT1.UserID
			INNER JOIN RoleMaster RM WITH (NOLOCK)
				ON UM1.RoleID = RM.RoleID
			WHERE CUT1.UserID = @UserID
		END;
		ELSE
		BEGIN
			SELECT TOP 1
				@RoleID = UM2.RoleID
			   ,@CompanyUserTypeID = ISNULL(RM1.CompanyUserTypeID, 0)
			FROM UserMaster UM2 WITH (NOLOCK)
			INNER JOIN RoleMaster RM1 WITH (NOLOCK)
				ON UM2.RoleID = RM1.RoleID
			WHERE UM2.UserID = @UserID
		END
		SET @IsKellyUser =
		CASE
			WHEN @UserID = @KellyUserID AND
				EXISTS (SELECT
						1
					FROM UserMaster WITH (NOLOCK)
					WHERE UserID = @UserID) THEN 1
			ELSE 0
		END;
		IF @IsKellyUser = 0
		BEGIN
			IF @UserID > 0
			BEGIN
				SELECT
					@RID = RoleID
				   ,@CompID = CompanyID
				FROM UserMaster WITH (NOLOCK)
				WHERE UserID = @UserID;
			END;
		END;


		DECLARE @IsHiringManager BIT = 0;
		--IF @RoleID in (7,13)  --Changed by Nevish for Role based access  
		IF @CompanyUserTypeID = 2
		BEGIN
			--select * from UserMaster  
			DECLARE @CMID INT = 0;
			SELECT
				@CMID = CMM.CommunityMemberID
			FROM UserMaster UM WITH (NOLOCK)
			INNER JOIN ClientUserTxn CUT WITH (NOLOCK)
				ON CUT.UserID = UM.UserID
			INNER JOIN CommunityClient CC WITH (NOLOCK)
				ON CC.ClientID = CUT.ClientID
					AND CC.IsActive = 1
			INNER JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK)
				ON CCMT.CommunityClientID = CC.CommunityClientID
					AND CCMT.IsActive = 1
			INNER JOIN CommunityMemberMaster CMM WITH (NOLOCK)
				ON CMM.Email = UM.UserEmail
			WHERE UM.UserID = @UserID
			AND UM.RoleID = 13; --Added by Nevish, for HiringManager Role only  

			IF (SELECT TOP 1
						CMRT.CommunityRoleID
					FROM CommunityMemberRoleTxn CMRT WITH (NOLOCK)
					WHERE CMRT.CommunityMemberID = @CMID
					AND CMRT.IsApproved = 1
					ORDER BY CMRT.CommunityRoleID ASC)
				<> 1
			BEGIN
				SET @IsHiringManager = 1;
			END;
			ELSE
			BEGIN
				SET @IsHiringManager = 0;
			END;
		END;

		--------------------------Start Search ------------------------------------  

		DECLARE @cnt INT = 1
		DECLARE @CndIDs TABLE (
			CandidateID INT
		   ,ID INT
		);
		INSERT INTO @CndIDs (CandidateID, ID)
			--SELECT CandidateID, @cnt FROM vw_CandidateBasicDetail CM WITH (NOLOCK)  
			SELECT DISTINCT
				CM.CandidateID
			   ,@cnt
			FROM [dbo].CandidateMaster CM WITH (NOLOCK)
			LEFT JOIN CandidateCompanyMaster CCM WITH (NOLOCK)
				ON CCM.CandidateID = CM.CandidateID
			WHERE ((@IsParentCompany = 1
			AND ((@CompanyID > 0
			AND CM.CompanyID = @CompanyID)
			OR ((@CompanyID = 0
			OR @CompanyID = -1)
			AND 1 = 1)))
			OR (@IsParentCompany = 0
			AND 1 = 1))
			AND ((@IsKellyUser = 0
			AND ((@CompanyID > 1
			AND (CM.CompanyID = @CompanyID
			OR (CCM.CompanyID = @CompanyID
			AND StatusID = 2
			AND CCM.IsActive = 1)))
			OR ((@CompanyID = 0
			OR @CompanyID = -1
			OR @CompanyID = 1)
			AND 1 = 1)))
			OR ((@IsKellyUser = 1
			AND @CompanyID = 1
			AND CM.CompanyID IN (3871, 3872))
			OR (@IsKellyUser = 1
			AND @CompanyID <> 0
			AND CM.CompanyID = @CompanyID)))
			AND ((@CountryID > 0
			AND (EXISTS (SELECT
					1
				FROM CandidateContactTxn CCT WITH (NOLOCK)
				LEFT JOIN AddressMaster AM WITH (NOLOCK)
					ON AM.AddressID = CCT.AddressID
				LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK)
					ON ZM.ZIPCodeID = AM.ZIPCodeID
				LEFT JOIN CityMaster CTM WITH (NOLOCK)
					ON CTM.CityID = ZM.CityID
				LEFT JOIN StateMaster SM WITH (NOLOCK)
					ON SM.StateID = CTM.StateID
				LEFT JOIN CountryMaster COM WITH (NOLOCK)
					ON SM.CountryID = COM.countryID
				WHERE SM.CountryID = @CountryID
				AND CM.CandidateID = CCT.CandidateID)
			OR CM.CountryID = @CountryID))
			OR (@CountryID = 0
			AND 1 = 1))
			--    -- Start Added for UCLA by Brett Wertz Jan 2022  
			--AND ((@CompanyUserTypeID IS NOT NULL AND @CompanyUserTypeID > 0 AND @CompanyUserTypeID = 4   
			--        AND EXISTS (SELECT 1 FROM [dbo].[UDF_Get_UserByAuthorityAlongWithSelf](@UserID)))  
			--    OR ((@CompanyUserTypeID IS NULL OR @CompanyUserTypeID <> 4) AND 1=1))  
			---- End Added for UCLA by Brett Wertz Jan 2022      
			AND EXISTS (SELECT
					1
				FROM [dbo].[UDF_CandidateAccessByCompanyandUser](@UserID)
				WHERE CID = CM.CandidateID)
			AND ((@ExcludeSATeam = 1
			AND ((@CompanyID > 1
			AND CM.CompanyID = @CompanyID)
			OR ((CM.CompanyID > 1
			OR (CCM.CompanyID > 1
			AND CCM.StatusID = 2
			AND CCM.ISActive = 1))
			AND 1 = 1)))
			OR ((@ExcludeSATeam IS NULL
			OR @ExcludeSATeam = 0)
			--AND NOT EXISTS (  
			--    SELECT CandidateID  
			--    FROM vw_HiredCandidateList a  WITH (NOLOCK)   
			--    WHERE a.CandidateID = CM.CandidateID)  

			AND NOT EXISTS (SELECT
					1
				FROM vw_Hired hc WITH (NOLOCK)
				--INNER JOIN Selection S WITH(NOLOCK) ON hc.Requirementid=S.Requirementid  
				WHERE hc.CandidateID = CM.CandidateID
				AND EmploymentProjectStatusMasterID IN (1, 9, 11) -- todo: commented AND HC.Actionid=7--ActionTaken=7  
			)

			AND NOT EXISTS ( -- hide direct hired or convert to perm candidates added by Vaibhavi on 16 Apr 2020 for Point 10 : requested by SourceAbled Data Integrity   
				SELECT
					CandidateID
				FROM vw_DirectHiredOrConvertToPermCandidateList a WITH (NOLOCK)
				WHERE a.CandidateID = CM.CandidateID)
			))
			AND (((@IsHotList > 0
			OR (@CandidateFlagStatus > 0
			AND @CandidateFlagStatus <> 100))
			AND 1 = 1)
			OR ((@IsHotList = 0
			AND @CandidateFlagStatus = 0)
			AND NOT EXISTS (SELECT
					CandidateID
				FROM vw_FlagCandidateList a1 WITH (NOLOCK)
				WHERE a1.CandidateID = CM.CandidateID)
			)
			OR (@IsHotList = 0
			AND @CandidateFlagStatus = 100
			AND NOT EXISTS (SELECT
					1
				FROM vw_CandidateWithResume CResume WITH (NOLOCK)
				WHERE CResume.CandidateID = CM.CandidateID)
			))


		--SELECT *, @cnt from @CndIDs  
		--------------- Zipcode wise Search ---------------------------------------  
		IF @ZipCode <> '0'
			AND @ZipCode <> ''
			AND @ZipCode IS NOT NULL
		BEGIN
			DECLARE @HighLatitude FLOAT;
			DECLARE @LowLatitude FLOAT;
			DECLARE @HighLongitude FLOAT;
			DECLARE @LowLongitude FLOAT;
			DECLARE @StartLatitude FLOAT;
			DECLARE @StartLongitude FLOAT;
			DECLARE @LatitudeRange FLOAT;
			DECLARE @LongitudeRange FLOAT;
			--PRINT @Zipcode  
			IF @Miles = ''
				OR @Miles IS NULL
				OR @Miles = 0 -----  Add Condition for @Mile is Zero then handle minimum Miles = 5  
			BEGIN
				SET @Miles = 5;
			END

			SELECT
				@StartLatitude = Latitude
			   ,@StartLongitude = Longitude
			--FROM Zipcodemaster WITH (NOLOCK)  
			FROM vw_AddressDetail WITH (NOLOCK)
			WHERE ZipCode = @ZipCode
			AND CountryID = @CountryID;

			SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
			SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
			SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
			SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
			SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));
			SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;

			--SElect 'Zipcode wise search', @LowLongitude, @HighLongitude, @LowLatitude, @HighLatitude  
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CandidateID
				   ,@cnt
				FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
				WHERE CM.Longitude BETWEEN @LowLongitude AND @HighLongitude
				AND CM.Latitude BETWEEN @LowLatitude AND @HighLatitude
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CM.CandidateID)
		END;

		--SELECT * from @CndIDs-- where ID = 1  
		-------------------- Resume Posted Date Range wise search--------------------------  
		IF @ResumePostedStart IS NOT NULL
		BEGIN
			IF @ResumePostedEnd IS NULL
				OR @ResumePostedEnd = ''
			BEGIN
				SET @ResumePostedEnd = GETDATE();
			--set @ResumePostedStart=cast('1753-1-1' as datetime)   
			END;
			SET @cnt = @cnt + 1

			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					canM.CandidateID
				   ,@cnt
				FROM CandidateMaster canM WITH (NOLOCK)
				LEFT JOIN CandidateResume CR WITH (NOLOCK)
					ON CR.CandidateID = canM.CandidateID
				LEFT JOIN SubmissionResume SR WITH (NOLOCK)
					ON SR.CandidateID = canM.CandidateID --Added by Nevish on 29th September 2022, for submission resume filter shows  
				WHERE CONVERT(DATE, ISNULL(SR.CreatedDate, ISNULL(CR.CreatedDate, canM.CreatedDate))) BETWEEN CONVERT(DATE, @ResumePostedStart) AND CONVERT(DATE, @ResumePostedEnd)
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = canM.CandidateID)

		--SELECT 'Posted Resume range'  

		END;

		-------------------- City Wise Search --------------------------  

		IF (@CityID > 0
			AND @CityID IS NOT NULL)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CM.CandidateID
				   ,@cnt
				FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
				WHERE CM.CityID = @CityID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CM.CandidateID)
		--SELECT 'City wise search'  
		END;
		-------------------- Source/Client/JobCoach Wise Search --------------------------  
		-------------------- Source Wise Search --------------------------  
		IF NOT (@CandidateSourceMasterID = 6
			AND @CandidateSourceTxnID = 3
			AND (@ProviderID <> 0
			OR @CompanyID <> 0))
		BEGIN
			IF (@CandidateSourceMasterID IS NOT NULL
				AND @CandidateSourceMasterID > 0)
			BEGIN
				SET @cnt = @cnt + 1
				INSERT INTO @CndIDs (CandidateID, ID)
					SELECT DISTINCT
						CanM.CandidateID
					   ,@cnt
					FROM CandidateMaster CanM WITH (NOLOCK)
					WHERE CanM.CandidateSourceMasterID = @CandidateSourceMasterID
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CanM.CandidateID)
			END;

			IF (@CandidateSourceTxnID IS NOT NULL
				AND @CandidateSourceTxnID > 0)
			BEGIN
				SET @cnt = @cnt + 1
				INSERT INTO @CndIDs (CandidateID, ID)
					SELECT DISTINCT
						CanM.CandidateID
					   ,@cnt
					FROM CandidateMaster CanM WITH (NOLOCK)
					WHERE CanM.CandidateSourceTxnID = @CandidateSourceTxnID
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CanM.CandidateID)
			END;
		END;

		-------------------- Client Wise Search --------------------------  
		IF (@ClientID IS NOT NULL
			AND @ClientID > 0)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CanM.CandidateID
				   ,@cnt
				FROM CandidateMaster CanM WITH (NOLOCK)
				WHERE (CanM.ClientID = @ClientID)
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CanM.CandidateID)
		END;

		-------------------- Company Wise Search --------------------------  
		IF (@CompanyID IS NOT NULL
			AND @CompanyID > 1)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CanM.CandidateID
				   ,@cnt
				FROM CandidateMaster CanM WITH (NOLOCK)
				LEFT JOIN CandidateCompanyMaster CCM WITH (NOLOCK)
					ON CCM.CandidateID = CanM.CandidateID
						AND CCM.StatusID = 2
						AND CCM.IsActive = 1
				WHERE (CanM.CompanyID = @CompanyID)
				OR CCM.CompanyID = @CompanyID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CanM.CandidateID)
		END;
		IF (@ProviderID IS NOT NULL
			AND @ProviderID > 1)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CanM.CandidateID
				   ,@cnt
				FROM CandidateMaster CanM WITH (NOLOCK)
				LEFT JOIN CandidateCompanyMaster CCM WITH (NOLOCK)
					ON CCM.CandidateID = CanM.CandidateID
						AND CCM.StatusID = 2
						AND CCM.IsActive = 1
				WHERE (CanM.CompanyID = @ProviderID)
				OR CCM.CompanyID = @ProviderID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CanM.CandidateID)
		END;

		-------------------- Job Coach Wise Search --------------------------  
		IF (@JobCoachID > 0
			AND @JobCoachID IS NOT NULL)
		BEGIN
			IF @JobCoachID IS NULL
				OR @CandidateSourceTxnID <> 9
			BEGIN
				SET @JobCoachID = 0
			END
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CanM.CandidateID
				   ,@cnt
				FROM CandidateMaster CanM WITH (NOLOCK)
				WHERE CanM.AssignedJobCoach = @JobCoachID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CanM.CandidateID)
		END;

		-------------------- Login Type Wise Search --------------------------  
		IF (@LoginTypeID > 0
			AND @LoginTypeID IS NOT NULL)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CanM.CandidateID
				   ,@cnt
				FROM CandidateMaster CanM WITH (NOLOCK)
				INNER JOIN CandidateLoginTypeTxn CLTT WITH (NOLOCK)
					ON CanM.CandidateID = CLTT.CandidateID
				WHERE CLTT.LoginTypeID = @LoginTypeID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CanM.CandidateID)
		END;

		-------------------- State Wise Search --------------------------  
		IF (@StateID > 0
			AND @StateID IS NOT NULL)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CM.CandidateID
				   ,@cnt
				FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
				WHERE CM.StateID = @StateID
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CM.CandidateID)
		END;
		-------------------- Job priority Status Search CandidateJobSearchPriority-------------------------- -- Added by Subathra On May 24 2023  
		IF (@JobSearchPriorityID > 0
			AND @JobSearchPriorityID IS NOT NULL)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CM.CandidateID
				   ,@cnt
				FROM vw_CandidateBasicDetail CM WITH (NOLOCK)
				WHERE  -- todo: commented CM.JobSearchPriorityID = @JobSearchPriorityID  AND 
				EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CM.CandidateID)
		END;

		-------------------- SearchString Wise Search --------------------------  
		IF (@SearchString IS NOT NULL
			AND @SearchString != '""')
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CandidateID
				   ,@cnt
				FROM ( -- Table name is 'X'  
					SELECT
						CR.CandidateID
					FROM CandidateResume CR WITH (NOLOCK)
					WHERE CONTAINS(CR.ResumeContent, @SearchString)
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CR.CandidateID)
					UNION
					SELECT
						CMM.CandidateID
					FROM vw_CandidateBasicSearch CMM WITH (NOLOCK)
					WHERE CONTAINS((CMM.CandidateName,
					CMM.Email,
					CMM.Mobile,
					CMM.Work,
					CMM.Fax
					-- todo: commented ,CMM.CandidateNm
					), @SearchString)
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CMM.CandidateID)
					UNION
					SELECT
						CAE.CandidateID
					FROM CandidateAdditionalEmail CAE WITH (NOLOCK)
					WHERE CONTAINS(AdditionalEmail, @SearchString)
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CAE.CandidateID)
					UNION
					SELECT
						CR.CandidateID
					FROM SkillMaster SM WITH (NOLOCK)
					CROSS APPLY (SELECT
							SkillID
						   ,SkillsID
						FROM SkillDetail WITH (NOLOCK)
						WHERE SkillID = SM.SkillID) sd
					CROSS APPLY (SELECT
							SkillsID
						   ,ResumeID
						FROM ResumeSkills WITH (NOLOCK)
						WHERE SkillsID = sd.SkillsID) RS
					CROSS APPLY (SELECT
							CandidateID
						FROM CandidateResume WITH (NOLOCK)
						WHERE ResumeID = RS.ResumeID) CR
					WHERE CONTAINS(SM.SkillName, @SearchString)
					AND EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CR.CandidateID)
					UNION
					SELECT
						CTX.CandidateID
					FROM CandidateTypeMaster CTT WITH (NOLOCK)
					INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)
						ON CTT.CandidateTypeId = CTX.CandidateTypeId
					WHERE -- todo CONTAINS(CTT.CandidateTypeText, @SearchString) AND
					 EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = CTX.CandidateID)
					GROUP BY CTX.CandidateID
					UNION
					SELECT
						cn.CandidateID
					FROM CandidateNotes cn WITH (NOLOCK)
					WHERE -- todo CONTAINS(Notes, @SearchString) AND
					 EXISTS (SELECT
							1
						FROM @CndIDs C
						WHERE C.CandidateID = cn.CandidateID)) X
		END;

		------------------   IsHotCandidate or @CandidateFlagStatus Wise Search ------------------------  
		IF @IsHotList > 0
			AND @CandidateFlagStatus = 5
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					Cfg.CandidateID
				   ,@cnt
				FROM CandidateFlag Cfg WITH (NOLOCK)
				WHERE Cfg.FlagID = 5
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = Cfg.CandidateID)
		END
		ELSE
		IF @IsHotList = 0
			AND @CandidateFlagStatus > 0
			AND @CandidateFlagStatus <> 100
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					Cfg.CandidateID
				   ,@cnt
				FROM CandidateFlag Cfg WITH (NOLOCK)
				WHERE Cfg.FlagID = @CandidateFlagStatus
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = Cfg.CandidateID)
		END

		--------------  Search by Role wise -------------------------------------------  

		--IF @RoleID in (7,13)  --Changed by Nevish for Role based access  
		IF @CompanyUserTypeID = 2
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					S1.CandidateID
				   ,@cnt
				FROM ClientUserTxn CUT1 WITH (NOLOCK)
				INNER JOIN RequirementMaster RM1 WITH (NOLOCK)
					ON RM1.ClientID = CUT1.ClientID
				INNER JOIN Selection S1 WITH (NOLOCK)
					ON RM1.RequirementID = S1.RequirementID
				INNER JOIN SingleSelection SS1 WITH (NOLOCK)
					ON S1.SelectionID = SS1.SelectionID
				INNER JOIN MultipleSelection MS1 WITH (NOLOCK)
					ON MS1.SelectionID = SS1.SelectionID
				INNER JOIN SubmissionTxn ST1 WITH (NOLOCK)
					ON ST1.MultipleSelectionID = MS1.MultipleSelectionID
				INNER JOIN SubmissionMaster SM1 WITH (NOLOCK)
					ON SM1.SubmissionID = ST1.SubmissionID
				WHERE CUT1.UserID = @UserID
				AND ((SS1.ActionID > 3
				AND SS1.ActionID <= 6)
				OR (SS1.ActionID = 3
				AND SM1.SubmissionStatus = 2))
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = S1.CandidateID)
				UNION
				SELECT DISTINCT
					rc.CandidateID
				   ,@cnt
				FROM vw_ReferredCandidates rc WITH (NOLOCK)
				LEFT JOIN Selection S1 WITH (NOLOCK)
					ON S1.CandidateID = rc.CandidateID
				LEFT JOIN SingleSelection SS1 WITH (NOLOCK)
					ON S1.SelectionID = SS1.SelectionID
				LEFT JOIN MultipleSelection MS1 WITH (NOLOCK)
					ON MS1.SelectionID = SS1.SelectionID
				LEFT JOIN RequirementMaster RM1 WITH (NOLOCK)
					ON RM1.RequirementID = S1.RequirementID
				LEFT JOIN ClientUserTxn CUT1 WITH (NOLOCK)
					ON CUT1.ClientID = RM1.ClientID
				WHERE ((SS1.ActionID IS NULL)
				OR (SS1.ActionID IS NOT NULL
				AND SS1.ActionID <= 6))
				AND (CUT1.UserID = @UserID
				OR EXISTS (SELECT
						1
					FROM ClientUserTxn CUT2 WITH (NOLOCK)
					WHERE CUT2.ClientID = rc.ClientID
					AND CUT2.UserID = @UserID)
				) -- added by Vaibhavi Raval on 1 Dec 2021 - to filter candidates by client for client candidate listing  
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = rc.CandidateID)
		END
		-- ELSE IF @CompanyUserTypeID IN (4) -- restrict Candidates for University roles (Brett Wertz Jan 2022)  
		--     BEGIN  
		--         SET @cnt = @cnt + 1  
		--         INSERT INTO @CndIDs(CandidateID, ID)   
		--         SELECT DISTINCT CandidateID, @cnt   
		--         FROM CandidateMaster   
		--         WHERE AssignedJobCoach IN (SELECT UserID FROM [dbo].[UDF_Get_UserByAuthorityAlongWithSelf](@UserID))  
		--     END  
		----------------- IsHiringManager / Employer Wise search -----------------------------------  
		IF @IsHiringManager = 1
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CID
				   ,@cnt
				FROM UDF_GetHiringManager_Candidates(@UserID)
				WHERE EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = CID)
				UNION
				SELECT DISTINCT
					rc.CandidateID
				   ,@cnt
				FROM vw_ReferredCandidates rc WITH (NOLOCK)
				LEFT JOIN Selection S1 WITH (NOLOCK)
					ON S1.CandidateID = rc.CandidateID
				LEFT JOIN SingleSelection SS1 WITH (NOLOCK)
					ON S1.SelectionID = SS1.SelectionID
				LEFT JOIN MultipleSelection MS1 WITH (NOLOCK)
					ON MS1.SelectionID = SS1.SelectionID
				LEFT JOIN RequirementMaster RM1 WITH (NOLOCK)
					ON RM1.RequirementID = S1.RequirementID
				LEFT JOIN ClientUserTxn CUT1 WITH (NOLOCK)
					ON CUT1.ClientID = RM1.ClientID
				WHERE ((SS1.ActionID IS NULL)
				OR (SS1.ActionID IS NOT NULL
				AND SS1.ActionID <= 6))
				AND (CUT1.UserID = @UserID
				OR EXISTS (SELECT
						1
					FROM ClientUserTxn CUT2 WITH (NOLOCK)
					WHERE CUT2.ClientID = rc.ClientID
					AND CUT2.UserID = @UserID)
				) -- added by Vaibhavi Raval on 1 Dec 2021 - to filter candidates by client for client candidate listing  
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = rc.CandidateID)
		END

		/*  
	       ---------------- Filter by Resume Exists ---------------------------------------------------  
	               IF @HasResume = 1  
	       BEGIN       
	         SET @cnt = @cnt + 1  
	        INSERT INTO @CndIDs(CandidateID, ID)  
	        SELECT VCR.CandidateID, @cnt  
	                                        FROM vw_CandidateWithResume VCR WITH (NOLOCK)  
	       SELECT 'Resume Exists wise search'  
	       END  
	    ---------------- Filter by Resume NOT Exists ---------------------------------------------------  
	               IF @HasResume = 0  
	       BEGIN       
	         SET @cnt = @cnt + 1  
	        INSERT INTO @CndIDs(CandidateID, ID)  
	        SELECT VCR.CandidateID, @cnt  
	                                       FROM CandidateMaster CM WITH (NOLOCK)   
	            LEFT JOIN vw_CandidateWithResume VCR WITH (NOLOCK)  
	             ON CM.CandidateID = VCR.CandidateID  
	          WHERE VCR.CandidateID is null  
	       SELECT 'Resume not Exists wise search'  
	     
	               END   
	       */
		--------------  Candidate Category Type Wise ------------------------------------------     
		IF (@CandidateTypeId <> 0
			AND @CandidateTypeId IS NOT NULL)
		BEGIN
			SET @cnt = @cnt + 1
			INSERT INTO @CndIDs (CandidateID, ID)
				SELECT DISTINCT
					CandidateID
				   ,@cnt
				FROM CandidateTypeTxn ctt WITH (NOLOCK)
				INNER JOIN CandidateTypeMaster CTM WITH (NOLOCK)
					ON ctt.CandidateTypeId = CTM.CandidateTypeId
				WHERE ctt.CandidateTypeId IN (@CandidateTypeId)
				AND CTM.IsActive = 1
				AND EXISTS (SELECT
						1
					FROM @CndIDs C
					WHERE C.CandidateID = ctt.CandidateID)
		END


		--    SELECT *,  @cnt  
		--      FROM @CndIDs tt  

		--SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN,   
		--          tt.CandidateID   
		--      FROM @CndIDs tt     

		---------------------------------------------------------------------------------------   
		IF OBJECT_ID('TEMPDB..#FinalCandidateList') IS NOT NULL
		BEGIN
			DROP TABLE #FinalCandidateList;
		END
		CREATE TABLE #FinalCandidateList (
			CandidateID INT
		   ,TotalCNT INT
		   ,SR INT IDENTITY (1, 1)
		)

		;
		WITH CandidateIDs
		AS
		(SELECT
				ROW_NUMBER() OVER (PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN
			   ,tt.CandidateID
			FROM @CndIDs tt)
		INSERT INTO #FinalCandidateList (CandidateID, TotalCNT)
			SELECT
				ttt.CandidateID
			   ,COUNT(1) OVER ()
			FROM CandidateIDs ttt
			INNER JOIN CandidateMaster CM WITH (NOLOCK)
				ON CM.CandidateID = ttt.CandidateID
			LEFT JOIN vw_ReferredCandidates rc WITH (NOLOCK)
				ON rc.CandidateID = CM.CandidateID
			WHERE RN = @cnt
			-- Start: Temporarily adding to restrict UCLA Candidates from displaying to non NON-UCLA users  
			AND ((@UserCompanyID <> @UclaCompanyID
			AND CM.CompanyID <> @UclaCompanyID)
			OR (@UclaCompanyID <> 0
			AND @UserCompanyID = @UclaCompanyID
			AND CM.CompanyID = @UclaCompanyID))
			-- End: Temporarily adding to restrict UCLA Candidates from displaying to non NON-UCLA users  
			AND ((@CandidateTypeId <> 4
			AND NOT EXISTS (SELECT
					1
				FROM dbo.[vw_NotSpecialNeedsCandidates] ctt WITH (NOLOCK)
				WHERE ctt.CandidateID = CM.CandidateID)
			)
			OR (@CandidateTypeId = 4
			AND 1 = 1))
			AND ((CM.OtherClientJobRestrictTime IS NULL
			AND 1 = 1)
			OR (((@ClientID > 0)
			AND (CM.OtherClientJobRestrictTime IS NOT NULL
			AND (CAST(GETDATE() AS DATE) < CAST(CM.OtherClientJobRestrictTime AS DATE)
			AND rc.ClientID = @ClientID))))
			OR ((@ClientID = 0
			OR @ClientID IS NULL)
			AND 1 = 1)
			)
			AND (
			(ISNULL(@SearchString, '""') = '""'
			AND dbo.UDF_CheckCompanyRestriction(1, CM.CandidateID, @UserID, NULL) = 0)
			OR (ISNULL(@SearchString, '""') <> '""'
			AND 1 = 1))
			ORDER BY CASE
				WHEN @OrderBy = 'Email' AND
					@SortBy = 'ASC' THEN CM.Email
			END ASC,
			CASE
				WHEN @OrderBy = 'Email' AND
					@SortBy = 'DESC' THEN CM.Email
			END DESC,
			CASE
				WHEN @OrderBy = 'FirstName' AND
					@SortBy = 'ASC' THEN CM.FirstName
			END ASC,
			CASE
				WHEN @OrderBy = 'FirstName' AND
					@SortBy = 'DESC' THEN CM.FirstName
			END DESC,
			CASE
				WHEN @OrderBy = 'CandidateID' AND
					@SortBy = 'ASC' THEN CM.CandidateID
			END DESC,
			CASE
				WHEN @OrderBy = 'CandidateID' AND
					@SortBy = 'DESC' THEN CM.CandidateID
			END DESC,
			CASE
				WHEN @OrderBy = 'CreatedDate' AND
					@SortBy = 'ASC' THEN CM.ProfileUpdatedOn
			END ASC,
			CASE
				WHEN @OrderBy = 'CreatedDate' AND
					@SortBy = 'DESC' THEN CM.ProfileUpdatedOn
			END DESC
			OFFSET @FirstRec ROWS
			FETCH NEXT @PageSize ROWS ONLY
		--OPTION (RECOMPILE);  

		--SELECT * FROM #FinalCandidateList as TT1 WITH (NOLOCK)   

		IF (@RoleID IN (7, 13)
			AND (@ClientID IS NULL
			OR @ClientID = 0))
		BEGIN
			SELECT
				@ClientID = ClientID
			FROM ClientUserTxn WITH (NOLOCK)
			WHERE UserID = @UserID
		END;

		SELECT
			CM.CandidateID
		   ,CM.CompanyID
		   ,ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.Email) AS CandidateName
		   ,(SELECT
					dbo.udf_GetCandidateNameForMasking(CM.CandidateID, @UserID, 0))
			AS CandidateNm
		   ,CM.MainAddress AS CandidateAddress
		   ,CM.Email
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Home, '-', '')
				ELSE STUFF(REPLACE(CM.Home, '-', ''), 1, 6, 'XXX-XXX-')
			END AS Home
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Mobile, '-', '')
				ELSE STUFF(REPLACE(CM.Mobile, '-', ''), 1, 6, 'XXX-XXX-')
			END AS Mobile
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Fax, '-', '')
				ELSE NULL
			END AS Fax
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN REPLACE(CM.Work, '-', '')
				ELSE STUFF(REPLACE(CM.Work, '-', ''), 1, 6, 'XXX-XXX-')
			END AS Work
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN CM.WorkExt
				ELSE NULL
			END AS WorkExt
		   ,CASE
				WHEN IsGAC.IsGetAccessOfCandidateByUserID = 1 THEN 1
				ELSE 0
			END AS HasMobileAccessIFSSIOH
		   ,CASE
				WHEN EXISTS (SELECT
							CandidateID
						FROM vw_CandidateCurrentStageIfSSIOH a WITH (NOLOCK)
						WHERE a.CandidateID = CM.CandidateID) AND
					(SELECT
							RoleID
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = @UserID)
					IN (4, 5) AND
					(SELECT
							CompanyID
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = @UserID)
					= 1 AND
					(NOT EXISTS (SELECT
							IsApproved
						FROM SendRequestForCandidate WITH (NOLOCK)
						WHERE RequestSentBy = @UserID
						AND CandidateID = CM.CandidateID
						AND ActionTakenBy IS NOT NULL)
					) THEN (SELECT
							UserID
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = (SELECT TOP 1
								UserID
							FROM MultipleSelection MS WITH (NOLOCK)
							JOIN SingleSelection SS WITH (NOLOCK)
								ON MS.SelectionID = SS.SelectionID
							JOIN Selection S WITH (NOLOCK)
								ON S.SelectionID = SS.SelectionID
								AND S.CandidateID = CM.CandidateID
							WHERE MS.ActionTaken IN (3, 4, 5, 6, 7)
							ORDER BY MS.ActionTaken DESC))
				ELSE 0
			END AS LastAccessIFSSIOH
		   ,canM.CreatedDate
		   ,canM.ProfileUpdatedOn
		   ,CSK.CandidateSkills
		   ,cand.SubmissionHistory
		   ,IsHotListed =
			CASE
				WHEN FLAGS.hotlisted >= 1 THEN 1
				ELSE 0
			END
		   ,IsDNC =
			CASE
				WHEN FLAGS.DNC >= 1 THEN 1
				ELSE 0
			END
		   ,CandidateFlagStatus =
			CASE
				WHEN FLAGS.UnSubscribe >= 1 THEN 1
				ELSE 0
			END
		   ,IsNotHireable =
			CASE
				WHEN FLAGS.Nothireable >= 1 THEN 1
				ELSE 0
			END
		   ,InActive =
			CASE
				WHEN FLAGS.InActive >= 1 THEN 1
				ELSE 0
			END
		   ,CM.VerifiedByEmail
		   , --------------• For Task:   Task 1462:Highlight Invalid Emails  
			PreferredCity =
			STUFF((SELECT
					', ' + RCityM.CityName
				FROM CandidateRelocation CRL WITH (NOLOCK)
				INNER JOIN CityMaster RCityM WITH (NOLOCK)
					ON RCityM.CityID = CRL.CityID
				WHERE CRL.CandidateID = CM.CandidateID
				FOR XML PATH (''))
			, 1, 2, '')
		   ,PreferredState =
			STUFF((SELECT
					', ' + RSM.StateName
				FROM CandidateRelocation CRL WITH (NOLOCK)
				INNER JOIN StateMaster RSM WITH (NOLOCK)
					ON RSM.StateID = CRL.StateID
				WHERE CRL.CandidateID = CM.CandidateID
				FOR XML PATH (''))
			, 1, 2, '')
		   ,
			--Company.CompanyName,  
			CompanyName =
			CASE
				WHEN canM.CompanyID = -1 AND
					canM.ClientID = -1 THEN canM.OtherCandidateSource
				WHEN canM.CompanyID = -1 AND
					canM.ClientID = 0 THEN canM.OtherCandidateSource
				WHEN canM.CandidateSourceTxnID = 7 THEN canM.OtherCandidateSource
				--WHEN canM.CandidateSourceMasterID = 12 THEN 'Website application'  
				WHEN canM.CandidateSourceTxnID = 9 AND
					canM.AssignedJobCoach <> 0 THEN (SELECT
							DisplayUserName
						FROM UserMaster WITH (NOLOCK)
						WHERE UserID = canM.AssignedJobCoach)
				WHEN canM.ClientID > 0 AND
					canM.CandidateSourceTxnID = 6 THEN client.ClientName
				WHEN canM.CompanyID > 0 AND
					canM.CandidateSourceTxnID IN (3, 4) THEN Company.CompanyName
				ELSE ''
			END
		   ,(SELECT
					ISNULL(
					STUFF((SELECT
							',' + CandidateTypeText
						FROM CandidateTypeMaster CTT WITH (NOLOCK)
						INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)
							ON CTT.CandidateTypeId = CTX.CandidateTypeId
						WHERE CTX.CandidateID = CM.CandidateID
						GROUP BY CandidateTypeText
						ORDER BY CandidateTypeText
						FOR XML PATH (''))
					, 1, 1, ''), '-'))
			AS CandidateType
		   ,(SELECT
					ISNULL((SELECT TOP 1
							CandidateNotes
						FROM CandidateTypeTxn WITH (NOLOCK)
						WHERE CandidateID = CM.CandidateID)
					, '-'))
			AS OtherNotes
		   ,(SELECT
					ISNULL(
					STUFF((SELECT
							',' + LTRIM(STR(CTT.CandidateTypeId))
						FROM CandidateTypeMaster CTT WITH (NOLOCK)
						INNER JOIN CandidateTypeTxn CTX WITH (NOLOCK)
							ON CTT.CandidateTypeId = CTX.CandidateTypeId
						WHERE CTX.CandidateID = CM.CandidateID
						ORDER BY CTT.CandidateTypeId
						FOR XML PATH (''))
					, 1, 1, ''), 0))
			AS CandidateTypeIds
		   ,CASE
				WHEN EXISTS (SELECT
							1
						FROM EmailNotificationToUser ENU WITH (NOLOCK)
						WHERE CandidateID = CM.CandidateID
						AND EmailTo IS NOT NULL
						AND EmailBody IS NOT NULL
						AND EmailSubject IS NOT NULL
						AND EmailSentTypeID IS NOT NULL
						AND CandidateID IS NOT NULL
						AND CAST(SentDate AS DATE) = CAST(GETDATE() AS DATE)) THEN 1
				ELSE 0
			END AS IfSendVerification
		   ,RCreate = (SELECT TOP 1
					CreatedDate
				FROM CandidateResume WITH (NOLOCK)
				WHERE CandidateID = CM.CandidateID
				ORDER BY CreatedDate DESC)
		   ,TotalCNT AS TotalCount
		   ,AM.Address1 AS Street
		   ,CM.CityID
		   ,CM.StateID
		   ,CM.CityName
		   ,CM.StateName
		   ,(SELECT
					ISNULL(
					STUFF((SELECT
							', ' +
							CASE
								WHEN U.UserID = 1 THEN 'Website application'
								ELSE DisplayUserName
							END
						FROM UserMaster U WITH (NOLOCK)
						WHERE U.UserID IN (SELECT
								UserID
							FROM CandidateAssignTxn WITH (NOLOCK)
							WHERE CandidateID = CM.CandidateID
							UNION
							SELECT
								AssignedJobCoach
							FROM CandidateMaster WITH (NOLOCK)
							WHERE CandidateID = CM.CandidateID)
						AND U.RoleID IN (3, 4, 5, 18, 19, 20)
						ORDER BY UserID
						FOR XML PATH (''))
					, 1, 1, ''), '-'))
			AS JobCoaches
		   ,ISNULL((SELECT
					CASE
						WHEN U.UserID = 1 THEN 'Website application'
						ELSE DisplayUserName
					END
				FROM UserMaster U WITH (NOLOCK)
				WHERE U.UserID IN (SELECT
						PrimaryPOCUserID
					FROM CandidatePrimaryPOCTxn WITH (NOLOCK)
					WHERE CandidateID = CM.CandidateID))
			, '-'
			) AS RangamPOC
		   ,HasResume = (
			CASE
				WHEN EXISTS (SELECT
							1
						FROM vw_CandidateWithResume VCR WITH (NOLOCK)
						WHERE VCR.CandidateID = CM.CandidateID) THEN 1
				ELSE 0
			END)
		   ,canM.CandidateCode
		   ,canM.CandidateSourceMasterID
		   ,canM.OtherCandidateSource
		   ,(SELECT TOP 1
					SourceText
				FROM CandidateSourceMaster WITH (NOLOCK)
				WHERE CandidateSourceMasterID = canM.CandidateSourceMasterID)
			AS SourceText
		   ,(SELECT TOP 1
					SourceText
				FROM CandidateSourceTxn WITH (NOLOCK)
				WHERE CandidateSourceTxnID = canM.CandidateSourceTxnID)
			AS SecondarySourceText
		   ,canM.OtherClientJobRestrictTime
		   ,ReferredEmployeeName = (SELECT TOP 1
					CASE
						WHEN RT.EmployeeFirstname IS NOT NULL THEN RT.EmployeeFirstname + ' ' + RT.EmployeeLastname
						ELSE NULL
					END
				FROM ReferralTalent RT WITH (NOLOCK)
				WHERE RT.TalentEmail = CM.Email)
		   ,(SELECT TOP 1
					CLTT.LoginTypeID
				FROM CandidateLoginTypeTxn CLTT WITH (NOLOCK)
				WHERE CLTT.CandidateID = canM.CandidateID
				AND CLTT.IsActive = 1
				ORDER BY CLTT.CandidateLoginTypeTxnID DESC)
			AS LoginTypeID
		   ,(SELECT TOP 1
					LTM.LoginTypeText
				FROM LoginTypeMaster LTM WITH (NOLOCK)
				INNER JOIN CandidateLoginTypeTxn CLTT WITH
				(NOLOCK)
					ON CLTT.LoginTypeID = LTM.LoginTypeID
				WHERE CLTT.CandidateID = canM.CandidateID
				AND CLTT.IsActive = 1
				ORDER BY CLTT.CandidateLoginTypeTxnID DESC)
			AS LoginTypeText
		   ,ShowEngagements = Company.ShowEngagements
		   ,EngProgramName = CompEP.ProgramName
		   ,EngProgramStartDate = CompEP.startdate
		   ,EngagementProgramCohortName = COH.CohortName
		   ,EngagementProgramGroupName = GRP.GroupName
		   ,CM.JobSearchPriorityID   -- Added by Subathra On May 24 2023  
		   ,CM.JobSearchPriorityText -- Added by Subathra On May 24 2023  
		   ,dbo.UDF_CheckCompanyRestriction(1, CM.CandidateID, @UserID, NULL) AS RestrictVisibility
		   ,ProviderName = (SELECT
					ISNULL(
					STUFF((SELECT DISTINCT
							', ' + CanComM.CompanyName
						FROM CandidateCompanyMaster CCM WITH (NOLOCK)
						LEFT JOIN CompanyMaster CanComM WITH (NOLOCK)
							ON CanComM.CompanyID = CCM.CompanyID
						WHERE CCM.CandidateID = CM.CandidateID
						AND CCM.StatusID = 2
						AND CCM.IsActive = 1
						FOR XML PATH (''))
					, 1, 1, ''), '-'))
		FROM #FinalCandidateList TT WITH (NOLOCK)
		INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK)
			ON TT.CandidateID = CM.CandidateID
		INNER JOIN CandidateMaster canM WITH (NOLOCK)
			ON canM.CandidateID = CM.CandidateID
		LEFT JOIN CandidateResume CR WITH (NOLOCK)
			ON CR.CandidateID = CM.CandidateID
		LEFT JOIN CompanyMaster Company WITH (NOLOCK)
			ON Company.CompanyID = CM.CompanyID
		LEFT JOIN ClientMaster client WITH (NOLOCK)
			ON client.ClientID = canM.ClientID
		LEFT JOIN dbo.vw_CandidateJobTypes CJT WITH (NOLOCK)
			ON CJT.CandidateID = CM.CandidateID
		LEFT JOIN dbo.vw_CandidateSkills CSK WITH (NOLOCK)
			ON CSK.CandidateID = CM.CandidateID
		LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)
			ON CCT.CandidateID = canM.CandidateID
		LEFT JOIN AddressMaster AM WITH (NOLOCK)
			ON CCT.AddressID = AM.AddressID
		LEFT JOIN (SELECT DISTINCT
				CandidateID
			   ,SUM(CASE
					WHEN cfg.Flagid = 5 THEN 1
					ELSE 0
				END) hotlisted
			   ,SUM(CASE
					WHEN cfg.Flagid = 9 THEN 1
					ELSE 0
				END) DNC
			   ,SUM(CASE
					WHEN cfg.Flagid = 8 THEN 1
					ELSE 0
				END) UnSubscribe
			   ,SUM(CASE
					WHEN cfg.Flagid = 10 THEN 1
					ELSE 0
				END) Nothireable
			   ,SUM(CASE
					WHEN cfg.Flagid = 11 THEN 1
					ELSE 0
				END) InActive
			FROM CandidateFlag cfg WITH (NOLOCK)
			WHERE cfg.FlagID IN (5, 8, 9, 10, 11)
			GROUP BY cfg.CandidateID) FLAGS
			ON FLAGS.CandidateID = CM.CandidateID
		LEFT JOIN (SELECT DISTINCT
				S.CandidateID
			   ,COUNT(DISTINCT S.SelectionID) AS SubmissionHistory
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK)
				ON S.SelectionID = MS.SelectionID
			WHERE MS.ActionTaken >= 3
			GROUP BY S.CandidateID) AS cand
			ON cand.CandidateID = CM.CandidateID
		LEFT JOIN (SELECT
				TT1.CandidateID
			   ,dbo.UDF_GetAccessOfCandidateByUserID(@UserID, TT1.CandidateID) AS IsGetAccessOfCandidateByUserID
			FROM #FinalCandidateList AS TT1 WITH (NOLOCK)) AS IsGAC
			ON IsGAC.CandidateID = CM.CandidateID
		LEFT JOIN vw_ReferredCandidates rc WITH (NOLOCK)
			ON rc.CandidateID = CM.CandidateID
		LEFT JOIN CandidateEngagementProgram CEP WITH (NOLOCK)
			ON CM.CandidateID = CEP.CandidateID
				AND Company.ShowEngagements = 1
				AND CEP.IsActive = 1
		LEFT JOIN CompanyEngagementProgram CompEP WITH (NOLOCK)
			ON CEP.CompanyEngagementProgramID = CompEP.CompanyEngagementProgramID
				AND CompEP.CompanyID = Company.CompanyID
		LEFT JOIN EngagementProgramCohort COH WITH (NOLOCK)
			ON CEP.EngagementProgramCohortID = COH.EngagementProgramCohortID
		LEFT JOIN EngagementProgramGroup GRP WITH (NOLOCK)
			ON CEP.EngagementProgramGroupID = GRP.EngagementProgramGroupID
		ORDER BY TT.SR

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		IF (@@error <> 0)
			EXEC uspErrorHandling;
	END CATCH;
END;

GO

