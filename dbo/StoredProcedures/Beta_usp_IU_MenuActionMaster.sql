CREATE PROCEDURE [Beta_usp_IU_MenuActionMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/20/2020
-- =============================================
@MenuActionID INT = 0
,@MenuActionName VARCHAR(100) = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				NOT EXISTS (
					SELECT 1
					FROM MenuActionMaster WITH (NOLOCK)
					WHERE MenuActionID = @MenuActionID
					)
				)
		BEGIN
			INSERT INTO [dbo].MenuActionMaster (MenuActionName,CompanyID )
			VALUES (@MenuActionName,@CompanyID )

			SET @ID = IDENT_CURRENT('MenuActionMaster')
		END
		ELSE
		BEGIN
			UPDATE [dbo].MenuActionMaster
			SET MenuActionName = @MenuActionName			
			WHERE MenuActionID = @MenuActionID AND CompanyID=@CompanyID
			SET @ID = @MenuActionID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

