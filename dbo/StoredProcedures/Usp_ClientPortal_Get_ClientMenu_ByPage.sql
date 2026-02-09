

CREATE PROCEDURE [Usp_ClientPortal_Get_ClientMenu_ByPage]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 27-12-2023
-- Description:	Get menu data based on controller and action
-- EXEC Usp_ClientPortal_Get_ClientMenu_ByPage 29
-- =============================================
@TenantMasterId AS INT = 0,
@Action AS nvarchar(64) = NULL,
@Controller AS nvarchar(64) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT TOP 1 CM.ClientMenuId
			,CM.ParentMenuId
			,CM.Name
			,CM.SortIndex
			,CM.Controller
			,CM.Action
			,CM.SectionLink
			,CM.IsDisplayed
			,CM.AuthorizationTypeId
			,CM.QueryParameters
			,CM.IsActive

			,TMMT.TenantMasterMenuTxnId
			,TMMT.CustomMenuName
			,TMMT.ForEmployee
			,TMMT.ForGuest
			,TMMT.RenderEmployeeMenu
			,TMMT.RenderGuestMenu
			,TMMT.TenantHeaderId
			 
			 ,TH.Header
			 ,TF.Footer
		FROM [dbo].[ClientMenu] CM WITH(NOLOCK)
		LEFT JOIN TenantMasterMenuTxn TMMT WITH(NOLOCK) ON CM.ClientMenuId = TMMT.ClientMenuId AND TMMT.TenantMasterId = @TenantMasterId
		LEFT JOIN TenantHeader TH WITH(NOLOCK) ON TMMT.TenantHeaderId = TH.TenantHeaderId
		LEFT JOIN TenantFooter TF WITH(NOLOCK) ON TMMT.TenantMasterId = TF.TenantMasterId
		WHERE CM.IsActive = 1 AND CM.Action = @Action AND CM.Controller = @Controller
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

