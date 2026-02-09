CREATE PROCEDURE [Beta_usp_GetAll_SuperMenuTxn_By_MenuID]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 10/21/2020	
-- =============================================
@MenuID INT=0
AS
BEGIN
	BEGIN TRY
		SELECT SMT.SuperMenuTxnID
			,SMAT.MenuID
			,SMAT.MenuActionID
			,SMT.PermissionID
			,MAM.MenuActionName
			,MM.MenuTitle
			,MM.Description
			,p.PermissionDescription
			,p.WebArea
			,SMAT.SuperMenuActionTxnID
		FROM SuperMenuTxn SMT WITH(NOLOCK)
		inner join SuperMenuActionTxn SMAT WITH(NOLOCK)
			ON SMAT.SuperMenuActionTxnID=smt.SuperMenuActionTxnID
		inner join MenuActionMaster MAM WITH(NOLOCK)
			ON MAM.MenuActionID=SMAT.MenuActionID
		inner join MenuMaster  MM WITH(NOLOCK)
			ON MM.MenuID=SMAT.MenuID
		inner join Permission P WITH(NOLOCK)
			ON P.PermissionID=SMT.PermissionID
		WHERE SMAT.MenuID=@MenuID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

