


CREATE PROCEDURE [Usp_SC_CaseManagement_GetAll_DD_RequestType]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 27-09-2023
-- Description:	Get all [CaseManagementRequest] type list
-- EXEC	Usp_GetAll_DD_RequestType 66
-- =============================================
@EntityID AS INT = NULL 
AS
BEGIN 
	SET NOCOUNT ON;

   SELECT 
     CAST(RequestTypeID AS NVARCHAR(MAX)) AS value
		 ,Name AS text 
   FROM CaseManagementRequestType  WITH(NOLOCK)
		WHERE EntityID = @EntityID AND IsActive=1  ;
END

GO

