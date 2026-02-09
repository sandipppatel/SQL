CREATE PROCEDURE [Beta_Usp_Get_Employment_WorkersCompORLiabilityInsDocument]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 02/25/2019
-- Description	: get EmploymentWorkersCompORLiabilityInsDocument for individual 
-- =============================================
@DocumentID INT = 0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT DocumentID
				,EmploymentWCorLInsID
				,DocumentName
				,DocumentFile
				,DocumentExtension
				,DocumentType
			FROM EmploymentWorkersCompORLiabilityInsDocument WITH(NOLOCK)
			WHERE DocumentID = @DocumentID AND CompanyID=@CompanyID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

