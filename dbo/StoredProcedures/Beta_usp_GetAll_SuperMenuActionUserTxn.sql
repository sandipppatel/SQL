

CREATE PROCEDURE [Beta_usp_GetAll_SuperMenuActionUserTxn]
	@UserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT SMAT.MenuActionID
			,SMAT.MenuID
			,SMAT.MenuActionID			
			,MAM.MenuActionName
			,MM.MenuTitle 
			,MM.Description
			,SMART.SuperMenuActionUserTxnID
			,smat.SuperMenuActionTxnID
			,@UserID as UserID
			,PMM.MenuTitle as ParentTitle
		FROM SuperMenuActionTxn SMAT WITH(NOLOCK)
		inner join MenuActionMaster MAM WITH(NOLOCK)
			ON MAM.MenuActionID=SMAT.MenuActionID
		inner join MenuMaster  MM WITH(NOLOCK)
			ON MM.MenuID=SMAT.MenuID		
		inner join MenuMaster  PMM WITH(NOLOCK)
			ON PMM.MenuID=mm.ParentID
		LEFT JOIN SuperMenuActionUserTxn SMART WITH(NOLOCK)
			ON SMART.SuperMenuActionTxnID=SMAT.SuperMenuActionTxnID AND SMART.UserID=@UserID
		Order by MenuTitle,MenuActionName asc



			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

