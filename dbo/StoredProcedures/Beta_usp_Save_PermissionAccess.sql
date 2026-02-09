

CREATE PROCEDURE [Beta_usp_Save_PermissionAccess]
--=================================================================================
-- Author		: Hrishikesh Nangare
-- Create date	: 20/12/2024
-- Description	: 

/*
DECLARE @PermissionData dbo.Beta_PermissionAccessType;

INSERT INTO @PermissionData (MenuID, MenuActionID, SuperMenuActionTxnID, IsView, IsAddEdit, IsDelete)
VALUES
	(190, 3, 231, 1, 0, 0)
	--(184, 3, 225, 1, 0, 0),
	--(185, 3, 226, 1, 0, 0)
	--,(186, 3, 227, 1, 0, 0)
	--,(81, 3, 11, 1, 0, 0)
EXEC Beta_usp_Save_PermissionAccess
	@CompanyID = 1, 
    @UserTypeID = 2,         
    @RoleID = 40,             
    @UserID = 0,             
    @ClientID = 0,    
	@SupportProviderID=0,
    @PermissionData = @PermissionData; 
*/
-- =================================================================================
@CompanyID TINYINT = 0,
@UserTypeID INT,
@RoleID INT,
@UserID INT,
@ClientID INT,
@SupportProviderID INT,
@PermissionData dbo.Beta_PermissionAccessType READONLY
AS
BEGIN
    BEGIN TRY
		SET NOCOUNT ON;

			DECLARE @SelectedPermissionIDs TABLE (PermissionID INT);

			INSERT INTO @SelectedPermissionIDs (PermissionID)
			SELECT DISTINCT 
				SM.PermissionID
			FROM dbo.SuperMenuTxn SM WITH (NOLOCK)
			INNER JOIN @PermissionData pd
				ON pd.SuperMenuActionTxnID = SM.SuperMenuActionTxnID

			IF (@RoleID > 0 AND @UserID = 0)
			BEGIN
				DELETE FROM RolePermission
				WHERE 
					CompanyID = @CompanyID
					AND RoleID = @RoleID
					--AND PermissionID IN (SELECT PermissionID FROM @SelectedPermissionIDs)

				INSERT INTO RolePermission(RoleID, PermissionID, CompanyID, LinkID, IsAdd, IsEdit, IsView, IsDelete)
				SELECT DISTINCT
					@RoleID AS RoleID,
					sp.PermissionID,
					@CompanyID AS CompanyID,
					NULL AS LinkID,
					MAX(CAST(pd.IsAddEdit AS INT)) AS IsAdd,
					MAX(CAST(pd.IsAddEdit AS INT)) AS IsEdit,
					MAX(CAST(pd.IsView AS INT)) AS IsView,
					MAX(CAST(pd.IsDelete AS INT)) AS IsDelete
				FROM @SelectedPermissionIDs sp
				INNER JOIN SuperMenuTxn sm
					on sm.PermissionID = sp.PermissionID
				INNER JOIN @PermissionData pd
					ON pd.SuperMenuActionTxnID = sm.SuperMenuActionTxnID
				WHERE 
					CompanyID = @CompanyID
					AND sp.PermissionID NOT IN (SELECT PermissionID FROM RolePermission WHERE RoleID = @RoleID)
				GROUP BY sp.PermissionID;

				SELECT 1 AS ID				
			END	
			
			IF (@RoleID > 0 AND @UserID > 0)
			BEGIN	
				DELETE FROM UserPermission
				WHERE 
					CompanyID = @CompanyID
					AND UserID = @UserID
					--AND PermissionID IN (SELECT PermissionID FROM @SelectedPermissionIDs)

				INSERT INTO UserPermission(UserID, PermissionID, CompanyID, LinkID, IsAdd, IsEdit, IsView, IsDelete)
				SELECT DISTINCT
					@UserID AS UserID,
					sp.PermissionID,
					@CompanyID AS CompanyID,
					NULL AS LinkID,
					MAX(CAST(pd.IsAddEdit AS INT)) AS IsAdd,
					MAX(CAST(pd.IsAddEdit AS INT)) AS IsEdit,
					MAX(CAST(pd.IsView AS INT)) AS IsView,
					MAX(CAST(pd.IsDelete AS INT)) AS IsDelete
				FROM @SelectedPermissionIDs sp
				INNER JOIN SuperMenuTxn sm
					ON sm.PermissionID = sp.PermissionID
				INNER JOIN @PermissionData pd
					ON pd.SuperMenuActionTxnID = sm.SuperMenuActionTxnID
				WHERE
					CompanyID = @CompanyID
					AND sp.PermissionID NOT IN (SELECT PermissionID FROM  UserPermission WHERE UserID = @UserID)
				GROUP BY sp.PermissionID;

				SELECT 1 AS ID	
			END	
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH
END

GO

