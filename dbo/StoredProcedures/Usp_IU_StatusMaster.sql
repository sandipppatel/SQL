CREATE PROCEDURE [Usp_IU_StatusMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Insert or update StatusMaster for individual 
	/*Parameters	: Exec [Usp_IU_StatusMaster] 1,N'Open','Open Requirement'
*/
	-- =============================================
	@StatusID INT = 0
	,@StatusName VARCHAR(50) = NULL
	,@StatusDescription VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@StatusName <> ''
				AND @StatusName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM StatusMaster WITH (NOLOCK)
						WHERE StatusID = @StatusID
						)
					)
			BEGIN
				INSERT INTO [dbo].StatusMaster (
					StatusName
					,StatusDescription
					)
				VALUES (
					@StatusName
					,@StatusDescription
					)

				SET @ID = IDENT_CURRENT('StatusMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].StatusMaster
				SET StatusName = @StatusName
					,StatusDescription = @StatusDescription
				WHERE StatusID = @StatusID

				SET @ID = @StatusID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

