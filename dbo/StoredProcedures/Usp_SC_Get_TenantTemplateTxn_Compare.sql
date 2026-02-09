CREATE PROCEDURE [Usp_SC_Get_TenantTemplateTxn_Compare]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 29-02-2024
-- Description:	Tenant Section for Comparasion
-- EXEC Usp_SC_Get_TenantTemplateTxn_Compare 330
-- =============================================
@TenantTemplateTxnId AS INT = 0 
AS
BEGIN
	 SELECT TOP 1 TT.TenantTemplateTxnId
      ,TT.TenantTemplateTypeId
      ,TT.TenantMasterId
      ,TT.Subject
      ,TT.Body
      ,TT.HashTags
      ,TT.IsActive
	  ,TT.Title
	  ,TT.TenantTemplateLayoutTxnId
	  ,TL.Layout	  
  FROM [dbo].[TenantTemplateTxn] TT WITH(NOLOCK) 
  LEFT JOIN TenantTemplateLayoutTxn TL WITH(NOLOCK) 
  ON TT.TenantTemplateLayoutTxnId = TL.TenantTemplateLayoutTxnId
  WHERE TT.TenantTemplateTxnId = @TenantTemplateTxnId;

  SELECT TOP 1 TT.TenantTemplateTxnId
      ,TT.TenantTemplateTypeId
      ,TT.TenantMasterId
      ,TT.Subject
      ,TT.Body
      ,TT.HashTags
      ,TT.IsActive
	  ,TT.Title
	  ,TT.TenantTemplateLayoutTxnId
	  ,TL.Layout	  
  FROM [dbo].[TenantTemplateHistoryTxn] TT WITH(NOLOCK) 
  LEFT JOIN TenantTemplateLayoutTxn TL WITH(NOLOCK) 
  ON TT.TenantTemplateLayoutTxnId = TL.TenantTemplateLayoutTxnId
  WHERE TT.TenantTemplateTxnId = @TenantTemplateTxnId
  ORDER BY TenantTemplateHistoryTxnId DESC;
END

GO

