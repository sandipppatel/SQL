


CREATE PROCEDURE [Beta_usp_IU_ReleaseNotes]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update ReleaseNotes individually
-- Parameters	: Exec [Usp_IU_ReleaseNotes] 1,N'Assessment',N'Assessment',1
-- =============================================
 @ReleaseID INT=0
,@Description VARCHAR(MAX) = ''
,@ReleaseDates DateTime = GETDATE
,@ReleaseType VARCHAR(50) = 'C'
,@CompanyID TINYINT=NULL
,@VersionNumber VARCHAR(50)=NULL
,@UserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@Description<>'' and @Description is not null)
		BEGIN
			IF (@ReleaseID =0 or NOT EXISTS (SELECT 1 FROM ReleaseNotes WHERE ReleaseID = @ReleaseID))
			BEGIN
				INSERT INTO [dbo].ReleaseNotes (
					[Description]
					,ReleaseDates
					,ReleaseType
					,CompanyID 
					,VersionNumber
					,UserID
					)
				VALUES (
					RTRIM(LTRIM(@Description))
					,@ReleaseDates
					,@ReleaseType
					,@CompanyID 
					,@VersionNumber
					,@UserID
					)

				SET @ID = IDENT_CURRENT('ReleaseNotes')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ReleaseNotes
				SET [Description] = RTRIM(LTRIM(@Description))
					,ReleaseDates = @ReleaseDates
					,ReleaseType = @ReleaseType
					,CompanyID=@CompanyID
					,VersionNumber=@VersionNumber
					,UserID=@UserID
				WHERE ReleaseID = @ReleaseID

				SET @ID = @ReleaseID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

