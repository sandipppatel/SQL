


CREATE PROCEDURE [Beta_usp_Delete_Conditionmaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 09-09-2019
	-- Description	: Delete Conditionmaster for individual 
	--Parameters	: Exec [Usp_Delete_Conditionmaster] @ConditionID=23435
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ConditionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM Conditionmaster WITH (NOLOCK) 
				WHERE ConditionID = @ConditionID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM Conditionmaster
			WHERE ConditionID = @ConditionID AND CompanyID=@CompanyID

			SET @ID = @ConditionID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

