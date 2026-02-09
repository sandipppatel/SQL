CREATE PROCEDURE [Usp_SC_DD_TicketRequestTypeTitle]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 18-06-2024  
-- Description: Get ticket category  
-- EXEC Usp_SC_DD_TicketRequestTypeTitle 4  

-- Update History :-      
 -- Updated By: Hrishikesh Nangare      
 -- Updated On: 06/03/2025       
 -- Description: Added input parameter @RequestTypeID
-- =============================================    
@ClientID AS INT = 0,
@RequestTypeID AS INT = 0
AS    
BEGIN    
	-- SET NOCOUNT ON added to prevent extra result sets from    
	-- interfering with SELECT statements.    
	SET NOCOUNT ON;    
  
	SELECT   
		CAST(RequestTypeTitleID AS NVARCHAR(50)) AS value,  
		Name AS text  
	FROM CaseManagementRequestTypeTitle WITH(NOLOCK)  
	WHERE ClientID = @ClientID
	AND RequestTypeID = @RequestTypeID;      
END

GO

