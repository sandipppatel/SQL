CREATE PROCEDURE [Beta_usp_Delete_Employment_WorkersCompORLiabilityInsDocument]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 02/25/2019
-- Description	: delete EmploymentWorkersCompORLiabilityInsDocument] for individual 
-- Parameters	: Exec [Beta_usp_Delete_Employment_WorkersCompORLiabilityInsDocument] 1,1
-- =============================================
@DocumentID INT = 0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DELETE FROM  EmploymentWorkersCompORLiabilityInsDocument 
		WHERE DocumentID=@DocumentID AND CompanyID=@CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

