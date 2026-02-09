CREATE PROCEDURE [Beta_UI_UpdateKeywordchecked]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 11/10/2023
-- Description	: Update keyword status
-- Parameters	: EXEC [Beta_UI_UpdateKeywordchecked]  16994, true 
-- =============================================
	
@RequirementSearchStringID  INT  = NULL,
@Ischecked BIT = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @ID INT = 0

             UPDATE Requirementsearchstring SET IsKeywordChecked = @Ischecked
				WHERE RequirementSearchStringID  = @RequirementSearchStringID

			 SET @ID = @RequirementSearchStringID
			 SELECT @ID
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

