CREATE PROCEDURE [Usp_Get_DocumentMaster] 
-- =============================================
-- Author: Nikita Shah
-- Create date	: 20-01-2016
-- Description	: DocumentMaster for individual DocumentID
--Parameters	: Exec [Usp_Get_DocumentMaster] @DocumentID=1
	
-- =============================================

@DocumentID INT=0AS
BEGIN
BEGIN try 
SET nocount ON; 
SELECT  DocumentID
,DocumentName
  FROM DocumentMaster With(NoLock)  WHERE DocumentID=@DocumentID
END try
BEGIN catch
EXEC dbo.Usperrorhandling 
END catch; 
END

GO

