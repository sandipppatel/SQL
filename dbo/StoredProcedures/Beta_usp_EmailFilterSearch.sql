CREATE PROCEDURE [dbo].[Beta_usp_EmailFilterSearch]
/*
	Author		: Sweta Rana
	Updated ON	: 19/08/2015
	Description	: Filter the Email
	Parameter	:
		Exec [Beta_usp_EmailFilterSearch]
			@PageNo			= 1
			, @PageSize			= 20
			, @SearchIn			= 0
			, @SearchInFolder	= 0
			, @SearchText		= ''
			, @ClientID			= 0
			, @EmailFolderID	= 0
			, @CompanyID		= 1
			, @FromEmailID		= 0
			,@IsArchive			= 0
			,@UserID			= 12476

		Select * from ClientMaster
*/
(
	@PageNo			INT				= 1,
	@PageSize		INT				= 20,
	@SearchIn		INT				= 0,	/* 1 = In Attachement and 2 = In Main Body */
	@SearchInFolder INT				= 1,	/* 1 = Current Folder and 2 = All Folder */
	@SearchText		NVARCHAR(2000)	= N'',
	@ClientID		INT				= 0,
	@EmailFolderID	INT				= 61,	/* 46 = Delete, 43 = Inbox, 44 = Archive, 21 = Delivery Failure */
	@CompanyID		INT				= 0,
	@FromEmailID	INT				= 0,
	@UserID			INT				= 0,	/* Must be valued: 16 = namy, 19 = s.p , 22 = hr */
	@IsArchive		BIT				= 0,
	@ClientIDs		VARCHAR(2000)	= NULL
)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		-- ====================================================================================================
		-- 1. DECLARE VARIABLES AND CONFIG LOOKUP
		-- ====================================================================================================

		DECLARE @PermissionID INT;
		DECLARE @CheckPermissionID INT = 0;
		
		-- Get PermissionID for a specific Group Policy
		SELECT @CheckPermissionID = KeyValue
		FROM AppConfig WITH (NOLOCK)
		WHERE KeyText = 'RangamWorks-Groups';
		
		SELECT @PermissionID = PermissionID
		FROM UserPermission WITH (NOLOCK)
		WHERE UserID = @UserID
			AND PermissionID = @CheckPermissionID;
		
		SET @PermissionID = ISNULL(@PermissionID, 0);
		
		-- Initialize other variables
		DECLARE
			@PersonalEmailFolderID INT = 0,
			@Email VARCHAR(255) = NULL,
			@FirstRec INT,
			@cnt INT = 1,
			@IsRangamcares INT = 0,
			@Inhouse INT = 0,
			@InHouseClientID INT = 110;

		-- Fetch AppConfig value for personal email folder
		SELECT @PersonalEmailFolderID = KeyValue
		FROM AppConfig
		WHERE KeyText = 'PersonalEmailFolderID';

		-- If personal email folder is specified, get email and FromEmailID info
		IF @EmailFolderID = @PersonalEmailFolderID
		BEGIN
			SELECT
				@Email = Email,
				@FromEmailID = FromEmailID
			FROM FromEmailMaster WITH (NOLOCK)
			WHERE UserID = @UserID AND IsPersonalEmail = 1;
		END

		-- Pagination logic
		SELECT @FirstRec = ((@PageNo - 1) * @PageSize);

		-- Get PermissionID for InHouse access
		SELECT @Inhouse = UM.PermissionID
		FROM UserPermission UM WITH (NOLOCK)
		JOIN Permission P WITH (NOLOCK) ON P.PermissionID = UM.PermissionID
		WHERE UM.UserID = @UserID AND P.PermissionDescription = 'HumanResource-IsInHouseAccess';

		-- Folder filter logic: If searching in all folders, reset @EmailFolderID
		SET @EmailFolderID = ISNULL(@EmailFolderID, 0);
		IF @SearchInFolder = 2 SET @EmailFolderID = 0;

		-- Handle null or empty search text (set to '""' for CONTAINS clause when no text is provided)
		SET @SearchText = ISNULL(NULLIF(LTRIM(RTRIM(@SearchText)), ''), '""');

		-- Normalize ClientIDs
		IF @ClientIDs IS NULL OR LTRIM(RTRIM(@ClientIDs)) = ''
			SET @ClientIDs = NULL;

		-- Clean up temp tables if they exist
		IF OBJECT_ID('tempdb..#BaseResult') IS NOT NULL DROP TABLE #BaseResult;
		IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL DROP TABLE #FinalResult;

		-- Create temp tables
		CREATE TABLE #BaseResult(ID INT, EmailReceiveFromSvcID INT);
		CREATE TABLE #FinalResult(ID INT, EmailReceiveFromSvcID INT);

		-- Check RangamCares permission
		SELECT @IsRangamcares = COUNT(1)
		FROM Permission P WITH (NOLOCK)
		WHERE P.PermissionID IN (
			SELECT PermissionID
			FROM RolePermission WITH (NOLOCK)
			WHERE RoleID IN (SELECT RoleID FROM UserRoles WHERE UserID = @UserID)
			UNION
			SELECT PermissionID
			FROM UserPermission WITH (NOLOCK)
			WHERE UserID = @UserID
		)
		AND P.PermissionDescription = 'Communication-IsRangamCares';

		-- Block access to RangamCares if permission not granted and search matches protected terms
		IF @IsRangamcares <= 0 AND (
			@SearchText LIKE '%rangamcares%' OR
			@SearchText LIKE '%rangamcares@rangam.com%' OR
			@SearchText LIKE '%cares@rangam.com%' OR
			@SearchText LIKE '%cares@rangam%'
		)
		BEGIN
			RETURN;
		END

		-- ====================================================================================================
		-- 2. LIVE DATABASE EMAIL SEARCH (INSERT INTO #BaseResult)
		-- ====================================================================================================

		INSERT INTO #BaseResult
		SELECT
			1 AS ID,
			ERM.EmailReceiveFromSvcID
		FROM EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
		LEFT JOIN EmailReceiveFromSvcRequirement ERSR WITH (NOLOCK)
			ON ERSR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT JOIN RequirementMaster RM WITH (NOLOCK)
			ON RM.RequirementID = ERSR.RequirementID
		LEFT JOIN EmailReceiveFromSvcCC ERFC WITH (NOLOCK)
			ON ERFC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT JOIN EmailReceiveFromSvcBCC ERFBCC WITH (NOLOCK)
			ON ERFBCC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT JOIN EmailReceiveFromSvcFromEmailTxn ERFFET WITH (NOLOCK)
			ON ERFFET.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		LEFT JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
			ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		WHERE
			-- ✅ 1. In-house / Assignment Filter
			(
				@Inhouse > 0
				OR (
					@Inhouse = 0 AND (
						RM.ClientID <> @InHouseClientID
						OR ISNULL(RM.RequirementID, 0) = 0
						OR RM.RequirementID IN (
							SELECT RequirementID
							FROM RequirementAssignTxn
							WHERE RequirementID = RM.RequirementID
								AND UserID = @UserID
								AND IsRequirementAssignedActive = 1
							UNION
							SELECT RequirementID
							FROM RequirementUserTxn
							WHERE RequirementID = RM.RequirementID
								AND (TeamLead = @UserID OR AccountManager = @UserID)
						)
					)
				)
			)
			-- ✅ 2. Company Filter
			AND (
				(@CompanyID > 0 AND ERM.CompanyID = @CompanyID)
				OR (@CompanyID = 0)
			)
			-- ✅ 3. Client Filter
			AND (
				(@ClientIDs IS NOT NULL AND RM.ClientID IN (SELECT data FROM dbo.Split(@ClientIDs, ','))) -- Assuming dbo.Split exists
				OR (@ClientIDs IS NULL)
			)
			-- ✅ 4. Folder & FromEmail Logic
			AND (
				-- CASE 1: Personal Email Folder
				(
					@PersonalEmailFolderID = ERM.EmailFolderID
					AND ERM.FromEmailID = @FromEmailID
					AND (
						(
							@FromEmailID > 0
							AND @EmailFolderID NOT IN (0, 48)
							AND (
								-- This OR logic is redundant and can be simplified, but preserved original structure
								ERM.EmailFolderID IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID)
								OR ERM.EmailFolderID NOT IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID)
							)
						)
						OR (@FromEmailID = 0 AND 1 = 1)
					)
					-- Additional filter: Specific folder when @EmailFolderID > 0, or default folders if = 0
					AND (
						(@EmailFolderID > 0 AND ERM.EmailFolderID = @EmailFolderID)
						OR (@EmailFolderID = 0 AND ERM.EmailFolderID IN (
							43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID
						))
					)
				)
				-- CASE 2: Other Email Folders (Non-Personal)
				OR
				(
					@PersonalEmailFolderID <> ERM.EmailFolderID
					AND (
						(
							@FromEmailID > 0
							AND @EmailFolderID NOT IN (0, 48)
							AND (
								ERM.EmailFolderID IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51)
							)
							AND ERM.FromEmailID = @FromEmailID
						)
						OR (@FromEmailID = 0 AND 1 = 1)
					)
					-- Additional filter: Specific folder when @EmailFolderID > 0, or default folders if = 0
					AND (
						(@EmailFolderID > 0 AND ERM.EmailFolderID = @EmailFolderID)
						OR (@EmailFolderID = 0 AND ERM.EmailFolderID IN (
							43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51
						))
					)
				)
			)
			-- ✅ 5. Search Text Filter (CONTAINS on Attachments or Body/Subject/From)
			AND (
				@SearchText = '""' -- No search text provided, allow all
				OR (
					@SearchIn = 1 -- Search in Attachment
					AND EXISTS (
						SELECT 1
						FROM EmailReceiveFromSvcAttachment ERA WITH (NOLOCK)
						WHERE ERA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							AND CONTAINS((AttachmentName, AttachedDocument), @SearchText)
					)
				)
				OR (
					(@SearchIn = 2 OR @SearchIn NOT IN (1, 2)) -- Search in Main Body (or default to main body)
					AND CONTAINS((EmailFrom, EmailBody, EmailSubject), @SearchText)
				)
			)
			-- ✅ 6. RangamWorks Group Policy (Access to candidate/company-specific emails)
			AND (
				(
					@PermissionID = 0
					AND NOT EXISTS ( -- User does NOT have group permission and candidate is NOT a Rangamworks candidate
						SELECT 1
						FROM CandidateRangamworksTxn cr WITH (NOLOCK)
						WHERE cr.CandidateID = ERC.CandidateID
							AND cr.CompanyID = ERC.CompanyID
					)
					-- OR CC/BCC Match for Personal Email (allows user to see their own CC/BCC emails)
					OR ERFC.CCTo LIKE '%' + @Email + '%'
					OR ERFBCC.BCCTo LIKE '%' + @Email + '%'
				)
				OR
				(
					@PermissionID > 0
					AND EXISTS ( -- User HAS group permission and candidate IS a Rangamworks candidate
						SELECT 1
						FROM CandidateRangamworksTxn cr WITH (NOLOCK)
						WHERE cr.CandidateID = ERC.CandidateID
							AND cr.CompanyID = ERC.CompanyID
					)
				)
			);

		-- ====================================================================================================
		-- 3. ARCHIVE DATABASE EMAIL SEARCH (INSERT INTO #BaseResult) - IF @IsArchive = 1
		-- ====================================================================================================

		IF (@IsArchive = 1)
		BEGIN
			INSERT INTO #BaseResult
			SELECT
				1 AS ID,
				ERM.EmailReceiveFromSvcID
			FROM [ArchiveDBData].Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
			-- Join archived requirement mapping
			LEFT JOIN [ArchiveDBData].Sourcepros.EmailReceiveFromSvcRequirement ERSR WITH (NOLOCK)
				ON ERSR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN [ArchiveDBData].Sourcepros.EmailReceiveFromSvcCandidate ERC WITH (NOLOCK)
				ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			-- Join current (live) requirements for assignment/client info
			LEFT JOIN RequirementMaster RM WITH (NOLOCK)
				ON RM.RequirementID = ERSR.RequirementID
			-- ✅ Exclude emails already in the main/live DB
			WHERE NOT EXISTS (
				SELECT 1
				FROM EmailReceiveFromSvcMaster WITH (NOLOCK)
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			)
			-- ✅ 1. Inhouse access OR user is assigned to requirement (same logic as live)
			AND (
				@Inhouse > 0
				OR (
					@Inhouse = 0 AND (
						RM.ClientID <> @InHouseClientID
						OR ISNULL(RM.RequirementID, 0) = 0
						OR RM.RequirementID IN (
							SELECT RequirementID
							FROM RequirementAssignTxn
							WHERE RequirementID = RM.RequirementID
								AND UserID = @UserID
								AND IsRequirementAssignedActive = 1
							UNION
							SELECT RequirementID
							FROM RequirementUserTxn
							WHERE RequirementID = RM.RequirementID
								AND (TeamLead = @UserID OR AccountManager = @UserID)
						)
					)
				)
			)
			-- ✅ 2. Company filter (same logic as live)
			AND (
				(@CompanyID > 0 AND ERM.CompanyID = @CompanyID)
				OR (@CompanyID = 0)
			)
			-- ✅ 3. Client filter (same logic as live)
			AND (
				(@ClientIDs IS NOT NULL AND RM.ClientID IN (SELECT data FROM dbo.Split(@ClientIDs, ',')))
				OR (@ClientIDs IS NULL)
			)
			-- ✅ 4. Folder access based on RangamCares permission (Different logic from live)
			AND (
				(@EmailFolderID > 0 AND (
					(@IsRangamcares > 0 AND ERM.EmailFolderID IN (52)) -- RangamCares can access folder 52
					OR
					(@IsRangamcares <= 0 AND ERM.EmailFolderID NOT IN (52) AND ERM.EmailFolderID = @EmailFolderID)
				))
				OR
				(@EmailFolderID = 0 AND (
					(@IsRangamcares > 0) -- Cares can access all
					OR
					(@IsRangamcares <= 0 AND ERM.EmailFolderID NOT IN (52))
				))
			)
			-- ✅ 5. Folder & FromEmail Logic (Repeats logic from live search, note the redundancy)
			AND (
				-- CASE 1: Personal Email Folder
				(
					@PersonalEmailFolderID = ERM.EmailFolderID
					AND ERM.FromEmailID = @FromEmailID
					AND (
						(
							@FromEmailID > 0
							AND @EmailFolderID NOT IN (0, 48)
							AND (
								-- This OR logic is redundant and can be simplified, but preserved original structure
								ERM.EmailFolderID IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID)
								OR ERM.EmailFolderID NOT IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID)
							)
						)
						OR (@FromEmailID = 0 AND 1 = 1)
					)
					-- Additional filter: Specific folder when @EmailFolderID > 0, or default folders if = 0
					AND (
						(@EmailFolderID > 0 AND ERM.EmailFolderID = @EmailFolderID)
						OR (@EmailFolderID = 0 AND ERM.EmailFolderID IN (
							43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51, @PersonalEmailFolderID
						))
					)
				)
				-- CASE 2: Other Email Folders (Non-Personal)
				OR
				(
					@PersonalEmailFolderID <> ERM.EmailFolderID
					AND (
						(
							@FromEmailID > 0
							AND @EmailFolderID NOT IN (0, 48)
							AND (
								ERM.EmailFolderID IN (43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51)
							)
							AND ERM.FromEmailID = @FromEmailID
						)
						OR (@FromEmailID = 0 AND 1 = 1 )
					)
					-- Additional filter: Specific folder when @EmailFolderID > 0, or default folders if = 0
					AND (
						(@EmailFolderID > 0 AND ERM.EmailFolderID = @EmailFolderID)
						OR (@EmailFolderID = 0 AND ERM.EmailFolderID IN (
							43, 47, 46, 21, 52, 13, 3, 1, 44, 45, 4, 16, 25, 51
						))
					)
				)
			)
			-- ✅ 6. Search Text Filter (same logic as live, but CONTAINS/attachments should use archive tables)
			AND (
				@SearchText = '""'
				OR (
					@SearchIn = 1
					AND EXISTS (
						SELECT 1
						FROM [ArchiveDBData].Sourcepros.EmailReceiveFromSvcAttachment ERA WITH (NOLOCK)
						WHERE ERA.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
							AND CONTAINS((AttachmentName, AttachedDocument), @SearchText)
					)
				)
				OR (
					(@SearchIn = 2 OR @SearchIn NOT IN (1, 2))
					AND CONTAINS((EmailFrom, EmailBody, EmailSubject), @SearchText)
				)
			)
			-- ✅ 7. RangamWorks Group Policy (same logic as live, but with archive candidate links)
			AND (
				(
					@PermissionID = 0
					AND NOT EXISTS (
						SELECT 1
						FROM CandidateRangamworksTxn cr WITH (NOLOCK)
						WHERE cr.CandidateID = ERC.CandidateID
							AND cr.CompanyID = ERC.CompanyID
					)
				)
				OR
				(
					@PermissionID > 0
					AND EXISTS (
						SELECT 1
						FROM CandidateRangamworksTxn cr WITH (NOLOCK)
						WHERE cr.CandidateID = ERC.CandidateID
							AND cr.CompanyID = ERC.CompanyID
					)
				)
			);
		END -- IF (@IsArchive = 1)

		-- ====================================================================================================
		-- 4. PAGINATION AND COUNTING
		-- ====================================================================================================

		INSERT INTO #FinalResult
		SELECT ID, EmailReceiveFromSvcID
		FROM #BaseResult;

		IF OBJECT_ID('tempdb..#EmailReceiveFromServerList') IS NOT NULL
		BEGIN
			DROP TABLE #EmailReceiveFromServerList
		END;

		-- Use a CTE to calculate counts and determine the final paged list
		WITH EmailReceiveFromServerCount AS (
			-- Live Data
			SELECT DISTINCT
				T.EmailReceiveFromSvcID,
				CASE WHEN EackF.AcknowledgeFlag = 1 THEN 0 ELSE 1 END AS UnreadCount,
				CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 ELSE 0 END AS ReplyCount,
				ERM.EmailActualDate
			FROM #FinalResult T
			INNER JOIN EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
				ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN EmailSendReceiveTxn EST WITH (NOLOCK)
				ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID

			UNION

			-- Archive Data (only included if @IsArchive = 1 and the ID is in #FinalResult from archive search)
			SELECT DISTINCT
				T.EmailReceiveFromSvcID,
				CASE WHEN EackF.AcknowledgeFlag = 1 THEN 0 ELSE 1 END AS UnreadCount,
				CASE WHEN EST.EmailReceiveFromSvcID IS NOT NULL THEN 1 ELSE 0 END AS ReplyCount,
				ERM.EmailActualDate
			FROM #FinalResult T
			INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM WITH (NOLOCK)
				ON T.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK)
				ON EackF.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN ArchiveDBData.Sourcepros.EmailSendReceiveTxn EST WITH (NOLOCK)
				ON EST.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
		)
		-- Calculate total, unread, and reply counts across the entire filter set, then apply pagination
		SELECT
			EmailReceiveFromSvcID,
			COUNT(1) OVER() AS TotalCount,
			SUM(UnreadCount) OVER() AS UnreadCount,
			SUM(ReplyCount) OVER() AS ReplyCount
		INTO #EmailReceiveFromServerList
		FROM EmailReceiveFromServerCount
		ORDER BY EmailActualDate DESC
		OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;

		-- ====================================================================================================
		-- 5. FINAL RESULT SET
		-- ====================================================================================================

		-- Final Email List: Combines Live and Archive Email Info with Flags
		IF @IsArchive = 1
		BEGIN
			-- Live Records
			SELECT
				ERM.EmailReceiveFromSvcID,
				ERM.EmailFrom,
				EmailSubject,
				FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
				ERM.EmailFolderID,
				ERM.FromEmailID,
				ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', CM.LastName), ' '), '') AS CandidateName,
				RM.RequirementCode,
				-- Acknowledge Flag (Live)
				(SELECT TOP 1 ISNULL(AcknowledgeFlag, 0)
				FROM EmailReceiveFromSvcACKFlag
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailReceiveFromSvcACKFlagID DESC) AS AcknowledgeFlag,
				-- Email Status (Live)
				(SELECT TOP 1 EmailStatusID
				FROM EmailSendReceiveTxn
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailSendReceiveTxnID DESC) AS EmailStatusID,
				CM.CandidateID,
				ERR.RequirementID,
				ERM.EmailActualDate,
				IsReply = CASE WHEN EXISTS (
					SELECT 1 FROM EmailSendReceiveTxn
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END,
				T.TotalCount,
				T.UnreadCount,
				T.ReplyCount,
				IsAttachmentExist = CASE WHEN EXISTS (
					SELECT 1 FROM EmailReceiveFromSvcAttachment
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END
			FROM #EmailReceiveFromServerList T
			INNER JOIN EmailReceiveFromSvcMaster ERM ON ERM.EmailReceiveFromSvcID = T.EmailReceiveFromSvcID
			LEFT JOIN EmailReceiveFromSvcCandidate ERC ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN EmailReceiveFromSvcRequirement ERR ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN RequirementMaster RM ON RM.RequirementID = ERR.RequirementID
			LEFT JOIN CandidateMaster CM ON ERC.CandidateID = CM.CandidateID

			UNION ALL

			-- Archived Records
			SELECT
				ERM.EmailReceiveFromSvcID,
				ERM.EmailFrom,
				EmailSubject,
				FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
				ERM.EmailFolderID,
				ERM.FromEmailID,
				ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', CM.LastName), ' '), '') AS CandidateName,
				RM.RequirementCode,
				-- Acknowledge Flag (Archive)
				(SELECT TOP 1 ISNULL(AcknowledgeFlag, 0)
				FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcACKFlag
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailReceiveFromSvcACKFlagID DESC) AS AcknowledgeFlag,
				-- Email Status (Archive)
				(SELECT TOP 1 EmailStatusID
				FROM ArchiveDBData.Sourcepros.EmailSendReceiveTxn
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailSendReceiveTxnID DESC) AS EmailStatusID,
				CM.CandidateID,
				ERR.RequirementID,
				ERM.EmailActualDate,
				IsReply = CASE WHEN EXISTS (
					SELECT 1 FROM ArchiveDBData.Sourcepros.EmailSendReceiveTxn
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END,
				T.TotalCount,
				T.UnreadCount,
				T.ReplyCount,
				IsAttachmentExist = CASE WHEN EXISTS (
					SELECT 1 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcAttachment
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END
			FROM #EmailReceiveFromServerList T
			INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster ERM ON ERM.EmailReceiveFromSvcID = T.EmailReceiveFromSvcID
			LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate ERC ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement ERR ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN RequirementMaster RM ON RM.RequirementID = ERR.RequirementID
			LEFT JOIN CandidateMaster CM ON ERC.CandidateID = CM.CandidateID

			ORDER BY EmailActualDate DESC
		END
		-- If IsArchive = 0, return only from Live
		ELSE
		BEGIN
			SELECT
				ERM.EmailReceiveFromSvcID,
				ERM.EmailFrom,
				EmailSubject,
				FORMAT(ERM.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate,
				ERM.EmailFolderID,
				ERM.FromEmailID,
				ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', CM.LastName), ' '), '') AS CandidateName,
				RM.RequirementCode,
				-- Acknowledge Flag (Live)
				(SELECT TOP 1 ISNULL(AcknowledgeFlag, 0)
				FROM EmailReceiveFromSvcACKFlag
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailReceiveFromSvcACKFlagID DESC) AS AcknowledgeFlag,
				-- Email Status (Live)
				(SELECT TOP 1 EmailStatusID
				FROM EmailSendReceiveTxn
				WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				ORDER BY EmailSendReceiveTxnID DESC) AS EmailStatusID,
				CM.CandidateID,
				ERR.RequirementID,
				ERM.EmailActualDate,
				IsReply = CASE WHEN EXISTS (
					SELECT 1 FROM EmailSendReceiveTxn
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END,
				T.TotalCount,
				T.UnreadCount,
				T.ReplyCount,
				IsAttachmentExist = CASE WHEN EXISTS (
					SELECT 1 FROM EmailReceiveFromSvcAttachment
					WHERE EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
				) THEN 1 ELSE 0 END
			FROM #EmailReceiveFromServerList T
			INNER JOIN EmailReceiveFromSvcMaster ERM ON ERM.EmailReceiveFromSvcID = T.EmailReceiveFromSvcID
			LEFT JOIN EmailReceiveFromSvcCandidate ERC ON ERC.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN EmailReceiveFromSvcRequirement ERR ON ERR.EmailReceiveFromSvcID = ERM.EmailReceiveFromSvcID
			LEFT JOIN RequirementMaster RM ON RM.RequirementID = ERR.RequirementID
			LEFT JOIN CandidateMaster CM ON ERC.CandidateID = CM.CandidateID

			ORDER BY ERM.EmailActualDate DESC
		END

		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

