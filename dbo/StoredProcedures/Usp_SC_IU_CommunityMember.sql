
CREATE PROCEDURE[Usp_SC_IU_CommunityMember]
-- =============================================
-- Author:		Suchit Khunt
-- Replica - Usp_IU_CommunityMember
-- Create date: 10-08-2021
-- Description:	IU Community Member
/* HISTORY
-----
Name		Date		Changes
Suchit		08-03-23	Security Enhancement
*/
-- =============================================
@CommunityClientID AS INT = 0,
@CommunityRoleID AS INT = NULL,
@CommunityRoleIDs AS NVARCHAR(1000) = NULL,
@ClientMemberTypeId AS INT = NULL,
@FirstName VARCHAR(50) = NULL,
@LastName VARCHAR(50) = NULL,
@Email VARCHAR(150) = NULL,
@UserID INT = 0,
@Token VARCHAR(4000) = '',
@ResetPasswordUrl VARCHAR(1000) = NULL,
@TenantMasterId AS INT = NULL,
@WantToAttendInterviewTraining AS BIT = NULL,
@WantToIsAttendIUTraining AS BIT = NULL,
@IsIUTrainingCompleted AS BIT = NULL,
@IsInterviewTrainingCompleted AS BIT = NULL,
@Title VARCHAR(150) = NULL,
@Division VARCHAR(1000) = NULL,
@ManagerName VARCHAR(150) = NULL,
@Location VARCHAR(500) = NULL,
@CandidateSourceMasterID INT = NULL,
@ClientID INT = NULL,
@CandidateSourceTxnID INT = NULL,
@OtherClientJobRestrictTime DATETIME = NULL,
@Phone VARCHAR(20) = NULL,
@PasswordHashEncoded AS NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL

AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @Name VARCHAR(100)
			   ,@CID INT = 0
			   ,@UserMasterID INT = 0
			   ,@isCandidateexists BIT = 0;

		BEGIN TRANSACTION;
		IF EXISTS (SELECT
					1
				FROM CommunityMemberMaster WITH (NOLOCK)
				WHERE Email = @Email)
		BEGIN
			SET @isCandidateexists = 1;
		END;

		IF @CommunityRoleID IN (3, 9)
		BEGIN

			IF NOT EXISTS (SELECT
						1
					FROM ClientHiringManagerMaster CHM WITH (NOLOCK)
					WHERE CHM.Email = @Email)
			BEGIN
				SET @Name = @FirstName + ' ' + @LastName;
				SET @CID = (SELECT
						ClientID
					FROM CommunityClient
					WHERE CommunityClientID = @CommunityClientID);

				EXEC [dbo].[Usp_SC_IU_ClientHiringManagerMaster] @ClientHiringManagerID = 0
																,@ClientHiringManagerName = @Name
																,@ClientID = @CID
																,@DepartmentID = NULL
																,@Email = @Email
																,@Phone = @Phone
																,@Fax = NULL
																,@Extension = NULL
																,@CreatedOrModifiedBy = NULL
																,@ZIPCode = NULL
																,@Token = @Token
																,@Title = @Title
																,@Division = @Division
																,@Location = @Location
																,@PasswordHashEncoded = @PasswordHashEncoded
																,@Salt = @Salt;

				IF NOT EXISTS (SELECT
							1
						FROM UserMaster WITH (NOLOCK)
						WHERE UserEmail = @Email)
				BEGIN

					INSERT INTO [dbo].UserMaster (UserEmail,
					Password,
					PasswordHashEncoded,
					Salt,
					RoleID,
					IsActive,
					IsRemote,
					DisplayUserName,
					CompanyID,
					IsCallScriptEnabled,
					LocationID)
						VALUES (@Email, 'NULL', @PasswordHashEncoded, @Salt, 13, 1, 0, LEFT(@Email, CHARINDEX('@', @Email) - 1), 1, 1, 1);
					SET @UserMasterID = IDENT_CURRENT('UserMaster');

					IF (@UserMasterID > 0)
					BEGIN
						EXEC Usp_SC_IU_ClientUserTxn @RoleID = 13
													,@ClientID = @CID
													,@UserID = @UserMasterID;

						EXEC Usp_SC_Web_Comm_IU_CommunityMember 0
															   ,@FirstName
															   ,@LastName
															   ,@Email
															   ,@CommunityClientID
															   ,@CommunityRoleID
															   ,@PasswordHashEncoded
															   ,@Salt
															   ,@ClientMemberTypeId
															   ,@Email
															   ,@UserMasterID
															   ,@Phone
															   ,@CommunityRoleIDs
															   ,@TenantMasterId
															   ,@WantToAttendInterviewTraining
															   ,@WantToIsAttendIUTraining
															   ,@IsIUTrainingCompleted
															   ,@IsInterviewTrainingCompleted
															   ,@Title = @Title
															   ,@Division = @Division
															   ,@ManagerName = @ManagerName
															   ,@Location = @Location
															   ,@CandidateSourceMasterID = @CandidateSourceMasterID
															   ,@ClientID = @ClientID
															   ,@CandidateSourceTxnID = @CandidateSourceTxnID
															   ,@OtherClientJobRestrictTime = @OtherClientJobRestrictTime;
					END;
				END;
				ELSE
				BEGIN
					SELECT
						@UserMasterID = UserID
					FROM UserMaster
					WHERE UserEmail = @Email;

					IF (@UserMasterID > 0)
					BEGIN
						EXEC Usp_SC_IU_ClientUserTxn @RoleID = 13
													,@ClientID = @CID
													,@UserID = @UserMasterID;

						EXEC Usp_SC_Web_Comm_IU_CommunityMember 0
															   ,@FirstName
															   ,@LastName
															   ,@Email
															   ,@CommunityClientID
															   ,@CommunityRoleID
															   ,@PasswordHashEncoded
															   ,@Salt
															   ,@ClientMemberTypeId
															   ,@Email
															   ,@UserMasterID
															   ,@Phone
															   ,@CommunityRoleIDs
															   ,@TenantMasterId
															   ,@WantToAttendInterviewTraining
															   ,@WantToIsAttendIUTraining
															   ,@IsIUTrainingCompleted
															   ,@IsInterviewTrainingCompleted
															   ,@Title = @Title
															   ,@Division = @Division
															   ,@ManagerName = @ManagerName
															   ,@Location = @Location
															   ,@CandidateSourceMasterID = @CandidateSourceMasterID
															   ,@ClientID = @ClientID
															   ,@CandidateSourceTxnID = @CandidateSourceTxnID
															   ,@OtherClientJobRestrictTime = @OtherClientJobRestrictTime;
					END;
				END;
			END;
		END;
		ELSE
		BEGIN
			EXEC Usp_SC_Web_Comm_IU_CommunityMember 0
												   ,@FirstName
												   ,@LastName
												   ,@Email
												   ,@CommunityClientID
												   ,@CommunityRoleID
												   ,@PasswordHashEncoded
												   ,@Salt
												   ,@ClientMemberTypeId
												   ,@Email
												   ,NULL
												   ,@Phone
												   ,@CommunityRoleIDs
												   ,@TenantMasterId
												   ,@WantToAttendInterviewTraining
												   ,@WantToIsAttendIUTraining
												   ,@IsIUTrainingCompleted
												   ,@IsInterviewTrainingCompleted
												   ,@Title = @Title
												   ,@Division = @Division
												   ,@ManagerName = @ManagerName
												   ,@Location = @Location
												   ,@CandidateSourceMasterID = @CandidateSourceMasterID
												   ,@ClientID = @ClientID
												   ,@CandidateSourceTxnID = @CandidateSourceTxnID
												   ,@OtherClientJobRestrictTime = @OtherClientJobRestrictTime;
		END;


		IF @isCandidateexists = 0
			AND @CommunityRoleID NOT IN (3, 9)
		BEGIN
			DECLARE @EmailBody VARCHAR(MAX) = (SELECT
					TemplateFile
				FROM TemplateMaster WITH (NOLOCK)
				WHERE TemplateID = 86);
			DECLARE @EmailToCandidateID INT = 0;
			SET @EmailBody = REPLACE(REPLACE(@EmailBody, '#CommAdmin#',
			ISNULL((SELECT
					CMP.FirstName + ' ' + CMP.LastName
				FROM CommunityMemberMaster CM WITH (NOLOCK)
				JOIN CommunityMemberProfile CMP
					ON CM.CommunityMemberID = CMP.CommunityMemberID
				WHERE CM.CommunityMemberID = @UserID)
			, '')), '#ClientName#',
			ISNULL((SELECT
					C.ClientName
				FROM CommunityMemberMaster CM WITH (NOLOCK)
				JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK)
					ON CM.CommunityMemberID = CCMT.CommunityMemberID
				JOIN CommunityClient CC WITH (NOLOCK)
					ON CC.CommunityClientID = CCMT.CommunityClientID
				JOIN ClientMaster C WITH (NOLOCK)
					ON C.ClientID = CC.ClientID
				WHERE CM.CommunityMemberID = @UserID)
			, ''));
			SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', @FirstName + ' ' + @LastName);
			SET @EmailBody = REPLACE(@EmailBody, '#Email#', @Email);
			SET @EmailBody = REPLACE(@EmailBody, '#Url#', (SELECT
					URLName + '/community#commLoginDiv'
				FROM WebsiteURL WITH (NOLOCK)
				WHERE URLID = 12)
			);
			SET @EmailBody = REPLACE(@EmailBody, '#CommunityName#',
			ISNULL((SELECT
					CC.CommunityClientName
				FROM CommunityMemberMaster CM WITH (NOLOCK)
				JOIN CommunityClientMemberTxn CCMT WITH (NOLOCK)
					ON CM.CommunityMemberID = CCMT.CommunityMemberID
				JOIN CommunityClient CC WITH (NOLOCK)
					ON CC.CommunityClientID = CCMT.CommunityClientID
				WHERE CM.CommunityMemberID = @UserID)
			, ''));
			INSERT INTO dbo.EmailToCandidate (FromEmailID,
			EmailTo,
			EmailSubject,
			EmailBody,
			EmailSentDate,
			EmailSentTypeID,
			UserTypeID,
			UserID)
				VALUES (1, @Email, 'Welcome to SourceAbled Community', REPLACE(@EmailBody, '#SubDomain#', @ResetPasswordUrl), GETDATE(), 9, -- community mail
				2, -- candidate 										
				1);
			SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');

			IF @EmailToCandidateID <> 0
			BEGIN
				EXEC Usp_SC_IU_Replica_EmailToCandidate @EmailToCandidateID;
			END;
		END;

		COMMIT TRANSACTION;

		SELECT
			1;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

