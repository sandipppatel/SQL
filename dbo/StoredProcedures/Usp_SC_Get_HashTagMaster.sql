


CREATE PROCEDURE [Usp_SC_Get_HashTagMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 25-06-2024   
-- =============================================  
@HashTagMasterId AS INT = 0  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
 SELECT TOP 1  
  HTM.HashTagMasterId,  
  HTM.Description,  
  HTM.Name,  
  HTM.TenantTemplateTypeId,  
  HTM.IsActive,  
  HTM.CreatedDate  
 FROM HashTagMaster HTM WITH(NOLOCK) WHERE HTM.HashTagMasterId = @HashTagMasterId;  
  
END

GO

