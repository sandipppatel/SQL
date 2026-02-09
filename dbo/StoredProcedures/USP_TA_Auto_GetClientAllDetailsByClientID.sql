



CREATE PROCEDURE [USP_TA_Auto_GetClientAllDetailsByClientID]
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 02/01/2025   
--Description : Get Client All Details From CLientMaster Table by passing Client    
--Parameters : Exec [USP_TA_Auto_GetClientAllDetailsByClientID] '1'    
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         02-01-2025               Abhishek                    Created the Procedure For Automation requriment  
----------------------------------------------------------------------------------------------------  
*/ 
@ClientID NVARCHAR(MAX) = ''
AS
 BEGIN
	SELECT 
		ClientID,
		ISNULL(ClientName,'') AS ClientName,
		ISNULL(IsActive,'') AS IsActive,
		ISNULL(CreatedDate,'') AS CreatedDate,
		ISNULL(Email,'') AS Email,
		ISNULL(Fax,'') AS Fax, 
		ISNULL(Mobile,'') AS Mobile 
	FROM ClientMaster WITH (NOLOCK)
	WHERE ClientID = @ClientID
 END

GO

