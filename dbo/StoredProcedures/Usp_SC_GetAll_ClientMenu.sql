
CREATE PROCEDURE [Usp_SC_GetAll_ClientMenu]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-07-2021
-- Description: Get client menu data
-- EXEC Usp_SC_GetAll_ClientMenu 23
-- ============================================= 
@TenantMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT CM.ClientMenuId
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
			 
		FROM [dbo].[ClientMenu] CM WITH(NOLOCK)
		LEFT JOIN TenantMasterMenuTxn TMMT WITH(NOLOCK) ON CM.ClientMenuId = TMMT.ClientMenuId AND TMMT.TenantMasterId = @TenantMasterId
		WHERE CM.IsActive = 1 
		order by CM.SortIndex
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

