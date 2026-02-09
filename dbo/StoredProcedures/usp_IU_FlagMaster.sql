CREATE PROCEDURE [usp_IU_FlagMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: Insert or update FlagMaster for individual 
/* 
	Parameters	: Exec [Usp_IU_FlagMaster] 
					@FlagID=1
					,@FlagName=N'Birthday'
*/
-- =============================================
	 @FlagID INT = 0
	,@FlagName VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@FlagName<>''
			AND @FlagName is not null)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM FlagMaster WITH (NOLOCK)
						WHERE FlagID = @FlagID
						)
					)
			BEGIN
				INSERT INTO [dbo].FlagMaster (FlagName)
				VALUES (RTRIM(LTRIM(@FlagName)))

				SET @ID = IDENT_CURRENT('FlagMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].FlagMaster
				SET FlagName = RTRIM(LTRIM(@FlagName))
				WHERE FlagID = @FlagID

				SET @ID = @FlagID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

