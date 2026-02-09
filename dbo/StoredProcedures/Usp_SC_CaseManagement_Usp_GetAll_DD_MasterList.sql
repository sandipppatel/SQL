




CREATE PROCEDURE [Usp_SC_CaseManagement_Usp_GetAll_DD_MasterList]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 27-09-2023
-- Description:	Get all master list
-- EXEC	Usp_GetAll_DD_MasterList 2, 'Entity', '010001'
-- =============================================
@ClientID AS INT = NULL,
@Name AS NVARCHAR(200) = NULL,
@SubCode AS NVARCHAR(200) = NULL
AS
BEGIN 
	SET NOCOUNT ON;

   SELECT 
     CAST(MasterListID AS NVARCHAR(MAX)) AS value
		 ,Value AS text 
   FROM CaseManagementMasterList WITH(NOLOCK) 
		WHERE ClientID = @ClientID AND Name = @Name
		AND SubCode = @SubCode AND IsActive=1
		ORDER BY SortOrder;
END

GO

