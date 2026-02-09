  
CREATE PROCEDURE [Usp_SC_Get_TenantDynamicContent]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 31-08-2024   
-- =============================================  
@TenantDynamicContentId AS INT = 0  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
 SELECT TOP 1  
  TenantDynamicContentId
  ,TenantMasterId
  ,TenantDynamicContentType
  ,DynamicContent
  ,CreatedBy
  ,CreatedDate
  ,UpdatedBy
  ,UpdatedDate
  ,LinkID
 FROM TenantDynamicContent   WITH(NOLOCK) WHERE TenantDynamicContentId = @TenantDynamicContentId;  
  
END

GO

