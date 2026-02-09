

CREATE PROCEDURE [usp_IU_ReleaseNotes]
-- =============================================
-- Author		: Nehal T
-- Create date	: 06/23/2016
-- Description	: Insert or update ReleaseNotes individually
-- Parameters	: Exec [Usp_IU_ReleaseNotes] 1,N'Assessment',N'Assessment',1
-- =============================================
 @ReleaseID INT=0
,@Description VARCHAR(MAX) = ''
,@ReleaseDates DateTime = GETDATE
,@ReleaseType VARCHAR(50) = 'C'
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
					)
				VALUES (
					RTRIM(LTRIM(@Description))
					,@ReleaseDates
					,@ReleaseType
					)

				SET @ID = IDENT_CURRENT('ReleaseNotes')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ReleaseNotes
				SET [Description] = RTRIM(LTRIM(@Description))
					,ReleaseDates = @ReleaseDates
					,ReleaseType = @ReleaseType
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

