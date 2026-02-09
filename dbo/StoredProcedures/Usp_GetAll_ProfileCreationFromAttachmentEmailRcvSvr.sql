CREATE PROCEDURE [Usp_GetAll_ProfileCreationFromAttachmentEmailRcvSvr]      
 -- =============================================      
 -- Author  : Haresh Kyada      
 -- Create date : 14-03-2018      
 -- Description : Get All Record of dbo.ProfileCreationFromAttachmentEmailRcvSvr      
 --Parameters : Exec [Usp_GetAll_ProfileCreationFromAttachmentEmailRcvSvr] 1,50   
   
 --Update History :-      
----------------------------------------------------------------------------------------------------      
--SrNo.                        UpdatedDate                      UpdatedBy                     Description  
--1.                           20-JAN-2025      Shailesh Desai                Added Portal Name ID in Select list  
  
 -- =============================================      
  
 @PageNo INT = 1      
 ,@PageSize INT = 50      
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;      
      
  IF (@PageSize = 0)      
   BEGIN      
    SELECT @PageSize = Count(0)      
    FROM ProfileCreationFromAttachmentEmailRcvSvr WITH (NOLOCK)      
   END      
      
  DECLARE @firstRecord INT      
      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
  SELECT ProfileCreationID      
   ,er.EmailReceiveFromSvcID      
   ,IsProfileCreated      
   ,EmailReceiveFromSvcAttachmentID     
   ,PM.PortalNameText    
  FROM ProfileCreationFromAttachmentEmailRcvSvr er WITH (NOLOCK)      
  INNER JOIN EmailReceiveFromSvcAttachment EA WITH (NOLOCK)      
   on EA.EmailReceiveFromSvcID=er.EmailReceiveFromSvcID  
  LEFT Join PortalNameMaster PM WITH(NOLOCK) ON PM.PortalNameID = er.PortalNameID  
  where IsProfileCreated = 0  and ea.DocumentExtension IN ('.docx','.doc','.pdf','.txt')      
  ORDER BY ProfileCreationID desc Offset @firstRecord rows      
      
  FETCH NEXT @pageSize rows ONLY      
  OPTION (RECOMPILE);      
 END TRY      
      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling      
 END CATCH;      
END

GO

