      
CREATE PROCEDURE [Beta_usp_GetAll_VendorDocument]      
 /*      
Author  : Sweta Rana      
Created On : 14 Dec 2023      
Description : Get All Vendor Documents          
EXEC Beta_usp_GetAll_VendorDocument 1,59,1,20,null,'CreatedDate',0,1      
=========================================================================================      
--SrNo.                        UpdatedDate                    UpdatedBy                     Description      
--1                            26-Dec-2023       Kruti tur                     Added time into CreatedDate ,ModifiedDate & VendorName      
--2                            04-Jan-2024       Kruti tur                     Changed Srno instead CreatedDate to get last uploaded record     
--3                            23-OCT-2025      Aravindhan                     Changes for search creted and updated by  
    
    
--SELECT TOP 5 * FROM VendorDocument ORDER BY 1 DESC    
=========================================================================================      
*/      
 @CompanyID TINYINT=NULL      
 ,@VendorID int =null      
 ,@PageNo INT = 1      
 ,@PageSize INT = 10      
 ,@SearchString VARCHAR(100) = NULL      
 ,@OrderBy VARCHAR(50) = 'CreatedDate'      
 ,@SortBy BIT = 0 --Asc=0 ,desc=1      
 ,@DocumentStatus BIT=0      
AS      
BEGIN      
 BEGIN TRY      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
  SET NOCOUNT ON      
      
      
  DECLARE @firstRecord INT      
  IF @PageNo=0      
   SET @PageNo=1      
  if(@PageSize=0)      
   begin      
    Select @PageSize=count(0) from VendorDocument VD WITH(NOLOCK)       
    WHERE ((@VendorID>0 AND VD.VendorID=@VendorID) OR 1=1)      
     AND ((DocumentStatus>0 AND VD.DocumentStatus=@DocumentStatus) OR 1=1)      
   end      
      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
        
  SELECT       
  ROW_NUMBER() OVER(ORDER BY (SELECT 1)) as Srno      
  ,VendorDocumentID      
      ,VendorID      
      ,FileDocument      
      ,FileType      
      ,FileExtension      
      ,FileName      
      ,DocumentStatus= CASE WHEN DocumentStatus=1 THEN 'Upload' ELSE 'Archieve' END      
       
    --  ,IsArchieve=CASE WHEN IsArchieve=1 THEN 0 ELSE 1 END      
  ,CAST(CASE WHEN IsArchieve = 1 THEN 0 ELSE 1 END AS BIT) AS IsArchieve    
    
      --,CreatedDate=convert(varchar(12),CreatedDate,101)      
   ,CreatedDate=convert(varchar(30),vd.CreatedDate,22)      
      ,CreatedByUserName=CRUM.DisplayUserName      
      --,ModifiedDate      
   ,ModifiedDate=convert(varchar(30),vd.ModifiedDate,22)      
      ,ModifiedByUserName=MRUM.DisplayUserName      
      ,VD.CompanyID      
   ,COUNT(VendorDocumentID) over() AS TotalCount      
  from VendorDocument VD with (nolock)      
  Left Join UserMaster CRUM on VD.CreatedBy=CRUM.userID      
  Left Join UserMaster MRUM on VD.ModifiedBy=MRUM.userID      
  where VD.CompanyID=@CompanyID AND VendorID=@VendorID      
   --AND DocumentStatus=@DocumentStatus      
   AND(      
    (      
     @SearchString <> '' --and  @SearchString <> '""'      
     AND @SearchString IS NOT NULL      
     )      
    AND FileName LIKE '%' + @SearchString + '%' OR
	CRUM.DisplayUserName LIKE '%' + @SearchString + '%' OR
                MRUM.DisplayUserName LIKE '%' + @SearchString + '%'  
          
   OR (      
    (      
     @SearchString IS NULL      
     OR @SearchString = ''      
     )      
    AND (1 = 1)      
    ))      
  ORDER BY Srno DESC Offset @firstRecord rows      
  FETCH NEXT @pageSize rows ONLY;      
      
      
  SELECT VendorName FROM VendorMaster where VendorID = @VendorID      
      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

