
CREATE PROCEDURE[Usp_SC_IU_SurveyProgramHiringManager]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 17-08-2021
-- Description: Register Survey Program Hiring Manager
-- =============================================
@SurveyProgramHiringManagerId AS INT = 0,
@Name AS nvarchar(128) = NULL,
@WWID AS nvarchar(128) = NULL,
@Title AS nvarchar(64) = NULL,
@Department AS nvarchar(64) = NULL,
@OperatingCompany AS nvarchar(64) = NULL,
@ManagerName AS nvarchar(128) = NULL,
@Location AS nvarchar(128) = NULL,
@Phone AS nvarchar(15) = NULL,
@Email AS nvarchar(64) = NULL,
@IsAdaErgMember AS bit = NULL,
@ParticipationReason AS nvarchar(1024) = NULL,
@Interests AS nvarchar(1024) = NULL,
@IUTrainingStatus AS nvarchar(64) = NULL,
@InterestInPeerBuddyOrMentorStatus AS nvarchar(32) = NULL,
@TenantMasterId AS int = NULL,
@SurveyStartDateTimeUtc AS datetime = NULL,
@SurveyCompletedDateTimeUtc AS datetime = NULL

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[SurveyProgramHiringManager]
           ([Name]
           ,[WWID]
           ,[Title]
           ,[Department]
           ,[OperatingCompany]
           ,[ManagerName]
           ,[Location]
           ,[Phone]
           ,[Email]
           ,[IsAdaErgMember]
           ,[ParticipationReason]
           ,[Interests]
           ,[IUTrainingStatus]
           ,[InterestInPeerBuddyOrMentorStatus]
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
           ,@IsAdaErgMember
           ,@ParticipationReason
           ,@Interests
           ,@IUTrainingStatus
           ,@InterestInPeerBuddyOrMentorStatus
           ,@TenantMasterId
           ,@SurveyStartDateTimeUtc
           ,@SurveyCompletedDateTimeUtc) 
		COMMIT TRANSACTION;

		SET @SurveyProgramHiringManagerId = IDENT_CURRENT('SurveyProgramHiringManager');
		SELECT @SurveyProgramHiringManagerId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

