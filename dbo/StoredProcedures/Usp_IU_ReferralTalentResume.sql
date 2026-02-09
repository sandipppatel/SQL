

CREATE PROCEDURE [Usp_IU_ReferralTalentResume]
-- =============================================
-- Author:		Suchit khunt
-- Create date: 04-08-2021
-- Description:	IU ReferralTalentResume
-- =============================================
@ReferralTalentId AS int = 0,
@FileName AS varchar(255) = '',
@FileType AS varchar(255)= '',
@FileExtension AS varchar(255)= '',
@FileContent AS varbinary(max) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[ReferralTalentResume]
           ([ReferralTalentId]
           ,[FileName]
           ,[FileType]
           ,[FileExtension]
           ,[FileContent]
           ,[CreatedDate])
		VALUES
           (@ReferralTalentId, 
            @FileName, 
            @FileType, 
            @FileExtension, 
            @FileContent,
            GETDATE())	
		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

