
CREATE PROCEDURE[Usp_SC_IU_SurveyProgramSupportTeam]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 17-08-2021
-- Description: Register Survey Program Hiring Manager
-- =============================================
@SurveyProgramSupportTeamId AS INT = 0,
@Name AS nvarchar(128) = NULL,
@WWID AS nvarchar(128) = NULL,
@Title AS nvarchar(64) = NULL,
@Department AS nvarchar(64) = NULL,
@OperatingCompany AS nvarchar(64) = NULL,
@ManagerName AS nvarchar(128) = NULL,
@Location AS nvarchar(128) = NULL,
@Phone AS nvarchar(15) = NULL,
@Email AS nvarchar(64) = NULL,
@IsMatchedWithDiverseAbility AS bit = NULL,
@InterestInPeerBuddyOrMentorStatus AS nvarchar(64) = NULL,
@IsNotifiedToManger AS bit = NULL,
@IsAdaErgMember AS bit = NULL,
@ParticipationReason AS nvarchar(1024) = NULL,
@QualityExperience AS nvarchar(1024) = NULL,
@VirtuallyWorkingStatus AS nvarchar(128) = NULL,
@CommittedForDiverseAbilityProgram AS nvarchar(128) = NULL,
@Interests AS nvarchar(1024) = NULL,
@IUTrainingStatus AS nvarchar(128) = NULL,
@Concern AS nvarchar(1024) = NULL,
@TenantMasterId AS int = NULL,
@SurveyStartDateTimeUtc AS datetime = NULL,
@SurveyCompletedDateTimeUtc AS datetime = NULL
AS 
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[SurveyProgramSupportTeam]
           ([Name]
           ,[WWID]
           ,[Title]
           ,[Department]
           ,[OperatingCompany]
           ,[ManagerName]
           ,[Location]
           ,[Phone]
           ,[Email]
           ,[IsMatchedWithDiverseAbility]
           ,[InterestInPeerBuddyOrMentorStatus]
           ,[IsNotifiedToManger]
           ,[IsAdaErgMember]
           ,[ParticipationReason]
           ,[QualityExperience]
           ,[VirtuallyWorkingStatus]
           ,[CommittedForDiverseAbilityProgram]
           ,[Interests]
           ,[IUTrainingStatus]
           ,[Concern]
           ,[TenantMasterId]
           ,[SurveyStartDateTimeUtc]
           ,[SurveyCompletedDateTimeUtc])
		VALUES
           (@Name
           ,@WWID
           ,@Title
           ,@Department
           ,@OperatingCompany
           ,@ManagerName
           ,@Location
           ,@Phone
           ,@Email
           ,@IsMatchedWithDiverseAbility
           ,@InterestInPeerBuddyOrMentorStatus
           ,@IsNotifiedToManger
           ,@IsAdaErgMember
           ,@ParticipationReason
           ,@QualityExperience
           ,@VirtuallyWorkingStatus
           ,@CommittedForDiverseAbilityProgram
           ,@Interests
           ,@IUTrainingStatus
           ,@Concern
           ,@TenantMasterId
           ,@SurveyStartDateTimeUtc
           ,@SurveyCompletedDateTimeUtc)
		COMMIT TRANSACTION;

		SET @SurveyProgramSupportTeamId = IDENT_CURRENT('SurveyProgramSupportTeam');
		SELECT @SurveyProgramSupportTeamId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

