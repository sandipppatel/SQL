CREATE PROCEDURE [Usp_SC_DD_TicketRequestType]    
-- =============================================    
-- Author:  Hrishikesh Nangare    
-- Create date: 06-03-2025  
-- Description: Get ticket request type  
-- EXEC Usp_SC_DD_TicketRequestType 4, 0  
-- =============================================    
@ClientID AS INT = 0,
@RequestTypeTitleID AS INT = 0
AS    
BEGIN    
   
	SET NOCOUNT ON;    
	
	DECLARE @RequestTypeID AS INT = 0
	DECLARE @EntityID AS INT = 0

	SELECT @RequestTypeID = RequestTypeID FROM CaseManagementRequestTypeTitle WITH(NOLOCK) WHERE RequestTypeTitleID=@RequestTypeTitleID
	SELECT @EntityID = EntityID FROM CaseManagementRequestType WITH(NOLOCK) WHERE RequestTypeID=@RequestTypeID

	SELECT   
		CAST(RequestTypeID AS NVARCHAR(50)) AS value,  
		Name AS text  
	FROM CaseManagementRequestType RT WITH(NOLOCK)  
	WHERE RT.ClientID = @ClientID
	AND RT.EntityID = @EntityID;  
    
END

GO

