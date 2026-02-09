CREATE PROCEDURE [Usp_SC_DD_GetUsers]     
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 2024-05-30      
-- Description: Get Users with Role Filter      
-- EXEC Usp_SC_DD_GetUsers 1, '2,4,1,13,41,45,39,64' 
-- EXEC Usp_SC_DD_GetUsers 1, 20, '2'

-- Update History :-                    
	-- Updated By: Hrishikesh Nangare	                  
	-- Updated On: 4/12/2024                    
	-- Description: Added parameter @CompanyID - For company wise ticketing system
-- =============================================      
--@CompanyID AS TINYINT = 0,
@ClientID AS INT = 0,      
@RoleIDs AS NVARCHAR(MAX) = NULL      
AS      
BEGIN      
		-- SET NOCOUNT ON added to prevent extra result sets from      
		-- interfering with SELECT statements.      
		SET NOCOUNT ON;    
		
		SELECT  DISTINCT     
			CAST(U.UserID AS NVARCHAR(50)) as value,       
			U.DisplayUserName + ' (' + U.UserEmail + ')' as text       
		FROM UserMaster U WITH (NOLOCK)      
		INNER JOIN ClientUserTxn CUT WITH (NOLOCK)       
		ON CUT.UserID  = U.UserID      
		INNER JOIN CaseManagementClient C WITH (NOLOCK)       
		ON C.ParentClientID  = CUT.ClientID  
		WHERE C.ClientID = @ClientID      
		AND (U.RoleID IN (SELECT Data FROM dbo.Split (@RoleIDs, ','))      
		OR ((@RoleIDs IS NULL OR @RoleIDs = '') AND 1 = 1))
		--AND U.CompanyID = @CompanyID;      
END

GO

