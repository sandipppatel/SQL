CREATE PROCEDURE [Beta_usp_GetAll_Employment_WorkersCompORLiabilityInsDocument]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 02/25/2019
-- Description	: Get Employment WorkersCompORLiabilityInsDocument for individual 
-- Parameters	: Exec [Beta_usp_GetAll_Employment_WorkersCompORLiabilityInsDocument] @ClientHiringDocumentID=1
-- =============================================
@EmploymentWCorLInsID INT=0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT  EDOC.DocumentID
			,EDOC.EmploymentWCorLInsID
			,EDOC.DocumentName
			,EDOC.DocumentFile
			,EDOC.DocumentExtension
			,EDOC.DocumentType 
		FROM EmploymentWorkersCompORLiabilityInsDocument EDOC WITH(NOLOCK) 
		WHERE EDOC.EmploymentWCorLInsID=@EmploymentWCorLInsID AND CompanyID=@CompanyID	
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

