
CREATE PROCEDURE [Beta_usp_Get_DocumentMaster] 
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: DocumentMaster for individual DocumentID
	--Parameters	: Exec [Usp_Get_DocumentMaster] @DocumentID=1
	
-- =============================================
	@CompanyID TINYINT=NULL
	,@DocumentID INT=0AS
BEGIN
	BEGIN try 
		SET nocount ON; 
		SELECT  DocumentID
			,DocumentName
		  FROM DocumentMaster With(NoLock)  
		  WHERE CompanyID=@CompanyID
			AND	 DocumentID=@DocumentID
	END try
	BEGIN catch
		EXEC dbo.Usperrorhandling 
	END catch; 
END

GO

