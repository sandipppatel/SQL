
CREATE PROCEDURE[Usp_SC_IU_ReferralTalent]
-- =============================================
-- Author:		Suchit khunt
-- Create date: 04-08-2021
-- Description:	IU ReferralTalent
-- =============================================
@ReferralTalentId AS INT = 0,
@TenantMasterId AS INT = 0,
@EmployeeFirstname AS nvarchar(64) = '',
@EmployeeLastname AS nvarchar(64)= '',
@EmployeeEmail AS nvarchar(128)= '',
@EmployeePhone AS nvarchar(15)= '',
@TalentFirstname AS nvarchar(64)= '',
@TalentLastname AS nvarchar(64)= '',
@TalentEmail AS nvarchar(128)= '',
@TalentPhone AS nvarchar(15)= '',
@TalentInterest AS nvarchar(512)= '',
@IsContact AS bit = 0,
@IsSubscribe AS bit = 0,
@FileName AS varchar(255) = NULL,
@FileType AS varchar(255)= NULL,
@FileExtension AS varchar(255)= NULL,
@FileContent AS varbinary(max) = NULL,
@TalentCountryId AS INT = 0,
@TalentZipcode AS nvarchar(12) = NULL

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[ReferralTalent]
           ([TenantMasterId]
           ,[EmployeeFirstname]
           ,[EmployeeLastname]
           ,[EmployeeEmail]
           ,[EmployeePhone]
           ,[TalentFirstname]
           ,[TalentLastname]
           ,[TalentEmail]
           ,[TalentPhone]
		   ,[TalentCountryId]
		   ,[TalentZipcode]
           ,[TalentInterest]
           ,[IsContact]
           ,[IsSubscribe]
		   ,[CreatedDate])
     VALUES
           (@TenantMasterId,
            @EmployeeFirstname, 
            @EmployeeLastname, 
            @EmployeeEmail, 
            @EmployeePhone, 
            @TalentFirstname, 
            @TalentLastname, 
            @TalentEmail, 
            @TalentPhone,
			@TalentCountryId,
			@TalentZipcode, 
            @TalentInterest, 
            @IsContact, 
            @IsSubscribe,
			GETDATE()) 
		COMMIT TRANSACTION;

		SET @ReferralTalentId = IDENT_CURRENT('ReferralTalent');

		IF (@FileContent IS NOT NULL)
		BEGIN
			EXEC Usp_IU_ReferralTalentResume @ReferralTalentId, @FileName, @FileType, @FileExtension, @FileContent;
		END;				

	SELECT @ReferralTalentId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

