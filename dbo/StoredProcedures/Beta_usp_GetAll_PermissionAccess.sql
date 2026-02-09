

CREATE PROCEDURE [Beta_usp_GetAll_PermissionAccess]
--=================================================================================
-- Author		: Hrishikesh Nangare
-- Create date	: 19/12/2024
-- Description	: 

/*
	EXEC Beta_usp_GetAll_PermissionAccess 
	@CompanyID=1,
	@RoleID=2,
	@UserID=0
	
	--@UserTypeID=0, 	
	--@ClientID=0,
	--@SupportProviderID=0,

*/
-- =================================================================================
@CompanyID TINYINT = 0
,@UserTypeID INT = 0
,@RoleID INT = 0
,@ClientID INT = 0
,@SupportProviderID INT = 0
,@UserID INT = 0
--,@ParentMenuID INT = 0
AS
BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
			
			SELECT DISTINCT				
				MM.MenuID,
				MM.ParentID,
				MM.MenuTitle,				
				SMA.SuperMenuActionTxnID,
				SMA.MenuActionID,				
				MAM.MenuActionName,
				P.WebArea				
			FROM 
				MenuMaster MM WITH(NOLOCK)
				INNER JOIN [dbo].[SuperMenuActionTxn] SMA WITH(NOLOCK)	
					ON MM.MenuID = SMA.MenuID				
				INNER JOIN [dbo].[MenuActionMaster] MAM WITH(NOLOCK)	
					ON SMA.MenuActionID = MAM.MenuActionID
				LEFT JOIN [dbo].[Permission] P WITH(NOLOCK)
					ON P.MenuID=MM.MenuID				
			WHERE 
				MM.CompanyID = @CompanyID
			ORDER BY MM.MenuTitle ASC
			
			IF(@RoleID > 0 AND @UserID = 0)
			BEGIN
				SELECT 
					P.MenuID,
					STRING_AGG(CAST(RP.PermissionID AS VARCHAR), ',') AS PermissionIDs,
					MAX(CASE WHEN RP.IsAdd = 1 THEN 1 ELSE 0 END) AS IsAdd,
					MAX(CASE WHEN RP.IsEdit = 1 THEN 1 ELSE 0 END) AS IsEdit,
					MAX(CASE WHEN RP.Isview = 1 THEN 1 ELSE 0 END) AS Isview,
					MAX(CASE WHEN RP.IsDelete = 1 THEN 1 ELSE 0 END) AS IsDelete					
				FROM 
					RolePermission RP
				INNER JOIN Permission P 
					ON P.PermissionID = RP.PermissionID
				INNER JOIN MenuMaster MM 
					ON MM.MenuID = P.MenuID
				WHERE 
					P.CompanyID = @CompanyID 
					AND RP.RoleID = @RoleID 
				GROUP BY  
					P.MenuID;
			END
			
			IF(@RoleID > 0 AND @UserID > 0)
			BEGIN
				SELECT 
					P.MenuID,
					STRING_AGG(CAST(UP.PermissionID AS VARCHAR), ',') AS PermissionIDs,
					MAX(CASE WHEN UP.IsAdd = 1 THEN 1 ELSE 0 END) AS IsAdd,
					MAX(CASE WHEN UP.IsEdit = 1 THEN 1 ELSE 0 END) AS IsEdit,
					MAX(CASE WHEN UP.Isview = 1 THEN 1 ELSE 0 END) AS Isview,
					MAX(CASE WHEN UP.IsDelete = 1 THEN 1 ELSE 0 END) AS IsDelete					
				FROM 
					UserPermission UP
				INNER JOIN Permission P 
					ON P.PermissionID = UP.PermissionID
				INNER JOIN 
					MenuMaster MM ON MM.MenuID = P.MenuID
				WHERE 
					P.CompanyID = @CompanyID 
					AND UP.UserID = @UserID 
				GROUP BY 
					P.MenuID;
			END

		END TRY
		BEGIN CATCH
			EXEC dbo.Usperrorhandling
		END CATCH
END

GO

