
CREATE PROCEDURE[Usp_SC_Web_Comm_IU_CommunityMember]
-- =============================================
-- Author:		Suchit Khunt
-- Create date:	07-02-2022
-- Description:	Insert Community member 
-- Affected Tables - CommunityMemberMaster, CommunityClientMemberTxn, CommunityMemberProfile, CommunityMemberActivation, CommunityMemberRoleTxn, CommunityMemberConfiguration
/* HISTORY
-----
Name		Date		Changes
Suchit		08-03-23	Security Enhancement
*/
-- =============================================
-- Add the parameters for the stored procedure here
@CommunityMemberID INT = 0,
@FirstName VARCHAR(50) = NULL,
@LastName VARCHAR(50) = NULL,
@Email VARCHAR(150) = NULL,

@CommunityClientID INT = 0,
@CommunityRoleID INT = NULL,
@PasswordHashEncoded AS NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL,
@CommunityTypeID INT = 0,
@PersonalEmail VARCHAR(150) = NULL,
@UserID INT = NULL,
@PhoneNo VARCHAR(150) = NULL,
@CommunityRoleIDs AS NVARCHAR(1000) = NULL,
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
@OtherClientJobRestrictTime DATETIME = NULL



AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		IF NOT EXISTS (SELECT
					1
				FROM CommunityMemberMaster WITH (NOLOCK)
				WHERE Email = @Email)
			AND (@Email IS NOT NULL
			AND @Email <> '')
			AND @CommunityMemberID = 0
		BEGIN
			DECLARE @CandidateID INT = 0
				   ,@Pw NVARCHAR(200) = NULL;
			SELECT
				@CommunityTypeID 'BEFORE'
			INSERT INTO [dbo].[CommunityMemberMaster] ([Email],
			[PasswordHashEncoded],
			[Salt],
			[CommunityMemberTypeID],
			[RegisteredDate],
			[JSEmail],
			[TenantMasterId],
			[WantToAttendInterviewTraining],
			[WantToIsAttendIUTraining],
			[IsIUTrainingCompleted],
			[IsInterviewTrainingCompleted])
				VALUES (@Email, @PasswordHashEncoded, @Salt, @CommunityTypeID, ---------------   2 = Employee & 1 = Admin
				GETDATE(), NULL, @TenantMasterId, @WantToAttendInterviewTraining, @WantToIsAttendIUTraining, @IsIUTrainingCompleted, @IsInterviewTrainingCompleted);

			SET @CommunityMemberID = IDENT_CURRENT('CommunityMemberMaster');


			IF (@CommunityRoleIDs IS NOT NULL
				AND @CommunityMemberID > 0)
			BEGIN
				EXEC Usp_IU_SA_CommunityMemberRoleTxn @CommunityMemberID
													 ,@CommunityRoleIDs;
			END;


			SELECT
				@CommunityTypeID 'AFTER'
			SELECT
				@CommunityTypeID
			FROM CommunityMemberMaster
			WHERE CommunityMemberID = @CommunityMemberID

			IF @CommunityMemberID > 0
			BEGIN
				IF (@CandidateID > 0
					AND NOT EXISTS (SELECT
							1
						FROM CandidateCommunityMappingTxn CCM WITH (NOLOCK)
						WHERE CCM.CandidateID = @CandidateID
						AND CCM.CommunityMemberID = @CommunityMemberID)
					)
				BEGIN
					INSERT INTO [dbo].[CandidateCommunityMappingTxn] ([CommunityMemberID],
					[CandidateID])
						VALUES (@CommunityMemberID, @CandidateID);
				END;
				INSERT INTO [dbo].[CommunityClientMemberTxn] ([CommunityMemberID],
				[CommunityClientID])
					VALUES (@CommunityMemberID, @CommunityClientID);
				IF @UserID IS NOT NULL
					AND @UserID > 0
				BEGIN
					INSERT INTO UserCommunityMappingTxn (CommunityMemberID,
					UserID)
						VALUES (@CommunityMemberID, @UserID);
				END;


				INSERT INTO CommunityMemberProfile (CommunityMemberID,
				FirstName,
				LastName,

				Title,
				Division,
				ManagerName,
				Location,
				CreatedDate,
				ModifiedDate,
				PhoneNo)
					VALUES (@CommunityMemberID, @FirstName, @LastName, @Title, @Division, @ManagerName, @Location, GETDATE(), NULL, @PhoneNo);
				INSERT INTO [dbo].[CommunityMemberActivation] ([CommunityMemberID],
				[IsActive],
				[ActivationDate],
				[DeactivationDate],
				[CommunityMemberRegistrationID])
					VALUES (@CommunityMemberID, 1, GETDATE(), NULL, NULL);
				-- add member as participant
				IF (@CommunityRoleID IS NOT NULL
					AND @CommunityRoleID > 0
					AND @CommunityRoleID <> 6)
				BEGIN
					INSERT INTO dbo.CommunityMemberRoleTxn ([CommunityMemberID],
					[CommunityRoleID],
					[CreatedDate],
					[Description],
					IsApproved,
					CommunityClientID)
						VALUES (@CommunityMemberID, 6, --participant
						GETDATE(), '', 1, @CommunityClientID),
						(@CommunityMemberID, @CommunityRoleID, GETDATE(), '', 1, @CommunityClientID);
				END;
				ELSE
				BEGIN
					INSERT INTO dbo.CommunityMemberRoleTxn ([CommunityMemberID],
					[CommunityRoleID],
					[CreatedDate],
					[Description],
					IsApproved,
					CommunityClientID)
						VALUES (@CommunityMemberID, 6, --participant
						GETDATE(), '', 1, @CommunityClientID);
				END;
				-- apply default setting for employee.
				INSERT INTO CommunityMemberConfiguration (CommunityMemberID,
				HideDeclinedEvents,
				NotifyOnEventInvitation)
					VALUES (@CommunityMemberID, 0, 1);
				-- member profile insert
				IF @CommunityMemberID > 0
					AND (NOT EXISTS (SELECT
							1
						FROM [dbo].[CommunityMemberProfile] WITH (NOLOCK)
						WHERE CommunityMemberID = @CommunityMemberID)
					)
				BEGIN
					INSERT INTO [dbo].[CommunityMemberProfile] ([CommunityMemberID],
					[FirstName],
					[LastName],
					[Title],
					[Division],
					[ManagerName],
					[Location],
					[CreatedDate],
					[PhoneNo],
					[IsFaculty])
						VALUES (@CommunityMemberID, @FirstName, @LastName, @Title, @Division, @ManagerName, @Location, GETDATE(), @PhoneNo, 0);
				END;
			END;
		--COMMIT TRANSACTION;
		END;
		SELECT
			@CommunityMemberID;
	END TRY
	BEGIN CATCH
		SELECT
			0;
		--IF @@TRANCOUNT > 0
		--    ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END;

GO

