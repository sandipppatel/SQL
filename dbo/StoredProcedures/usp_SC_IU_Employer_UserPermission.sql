CREATE PROCEDURE [dbo].[usp_SC_IU_Employer_UserPermission]
(
	@ClientID INT
	
)
AS
BEGIN
	BEGIN TRY
		
INSERT INTO UserPermission(um.userid, p.PermissionID, um.CompanyID, IsAdd, IsEdit, IsView, IsDelete)

SELECT 
    um.userID,
    P.PermissionID,
    P.CompanyID,
    0 AS CanAdd,
    0 AS CanEdit,
    1 AS CanView,
    0 AS CanDelete
FROM usermaster um 
INNER JOIN ClientUserTxn cut ON cut.UserID = um.UserID
INNER JOIN rolemaster rm ON rm.RoleID = um.RoleID
LEFT JOIN Permission P ON 1 = 1  -- To get all permissions even if not assigned
WHERE
    P.PermissionDescription IN (
        'ProgramDashboard-OverAll',
        'Requirement-RequirementOrders'
    )
    AND um.RoleID IN (60,56,57,40)
    AND cut.ClientID = @ClientID
    AND NOT EXISTS (
        SELECT 1 
        FROM UserPermission rp
        WHERE rp.PermissionID = P.PermissionID 
          AND rp.UserID = um.UserID
    )


	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

