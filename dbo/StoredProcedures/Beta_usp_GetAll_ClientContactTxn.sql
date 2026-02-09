CREATE PROCEDURE [Beta_usp_GetAll_ClientContactTxn]  
 /*  
Author  : HARESH KYADA  
Created On : 29/09/2017  
Description : Client ContactDetails...............  
Parameters : EXEC  [dbo].[Beta_usp_GetAll_ClientContactTxn] @CompanyID=1,@ClientID=31,  
    @PageNo = 1,  
    @PageSize = 50,  
    @SearchString='""',  
    @OrderBy= '',  
    @SortBy=0  
      
*/  
------------------------------------------------------------------------------------------------------  
--SrNo.                        UpdatedDate                    UpdatedBy                     Description  
--1                            29-Feb-2023       Kruti tur                     Added ORDER BY ASC for vm manager(ClientContactName) - 10096  
------------------------------------------------------------------------------------------------------  
 @CompanyID TINYINT=NULL  
 ,@ClientID int =null  
 ,@PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ClientContactName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@InActive BIT = 0  
 ,@IsClientActive BIT=0  
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  IF @OrderBy=''  
   BEGIN  
    SET @OrderBy='ClientContactName'  
   END  
  IF @SearchString='""'  
   BEGIN  
    SET @SearchString=NULL  
   END  
  IF @ClientID=0  
   BEGIN  
    SET @ClientID=NULL  
   END  
  
  DECLARE @firstRecord INT  
    
  SET @firstRecord = (@pageNo - 1) * @pageSize  
    
  IF(@PageSize=0)  
   BEGIN  
    SELECT @PageSize=COUNT(0)   
    FROM ClientContactTxn CCT WITH (NOLOCK)  
     WHERE CCT.CompanyID=@CompanyID   
      AND ClientID = ISNULL(@ClientID,clientID)  
      
   END  
    
  IF(@PageSize=0)  
   SET @PageSize=1  
  
     ;WITH CRoleName as (  
     select Distinct CH1.ClientID,RM.RoleID, Am.DisplayUserName  
        FROM ClientMaster CM1 WITH(NOLOCK)  
         LEFT JOIN ClientHoldingTxn CH1 WITH(NOLOCK)  
          ON CM1.ClientID=CH1.ClientID AND ch1.IsActive=1  
         LEFT JOIN UserMaster AM WITH(NOLOCK)  
          ON CH1.UserID=AM.UserID  
         LEFT JOIN RoleMaster RM WITH(NOLOCK)  
          ON RM.RoleID=CH1.RoleID  
          Where RM.RoleID in (30,11,12,2,33,34,24)  
       
     )  
  SELECT  ClientContactTxnID  
   ,CCT.ClientID  
   ,ClientContactName  
   ,CCT.Email  
   ,ContactNumber=stuff(stuff(ContactNumber, 4, 0, '-'), 8, 0, '-')   
   ,Title  
   ,CCT.IsActive  
   ,AM.FullAddress     
   ,CM.ClientName  
    ,AccountManager = (  
    STUFF((select ','+ DisplayUserName  
        FROM CRoleName   
          Where RoleID in (2,33,34)  
          AND ClientID = CCT.ClientID for XML PATH('')),1,1,'')  
    )  
   ,BusinessDevelopmentManager = (  
    STUFF((select ','+ DisplayUserName  
        FROM ClientHolding CH   
      INNER JOIN UserMaster UM ON um.UserID=CH.BusinessDevelopmentManagerID  
          Where ClientID = CCT.ClientID FOR XML PATH('')),1,1,''))  
   ,ServiceDeliveryManagr = (  
    STUFF((select ','+ DisplayUserName  
        FROM CRoleName  
          Where RoleID in (30,11,12)  
          AND ClientID = CCT.ClientID FOR XML PATH('')),1,1,'')  
    )  
    ,MPS.MSPName  
   ,COUNT(ClientContactTxnID) OVER() AS TotalCount  
   ,CreatedDate=Convert(varchar(12),CCT.CreatedDate,101)  
   ,CCT.IsPrimary -- Added by Nipul Parikh on 06/09/2022  
  FROM ClientContactTxn CCT WITH (NOLOCK)  
  INNER JOIN ClientMaster CM WITH (NOLOCK)  
   ON CM.ClientID=CCT.ClientID  
  LEFT JOIN MSPMaster MPS WITH (NOLOCK)  
    ON MPS.MSPMasterID=CM.MSPMasterID  
  LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID    
  --WHERE CCT.CompanyID=@CompanyID   
  -- AND CCT.ClientID = ISNULL(@ClientID,CCT.clientID)  
  -- AND ((@IsClientActive=0 AND 1=1) OR (@IsClientActive=1 AND CM.IsActive=1))  
  -- AND (((@SearchString <> '' AND @SearchString IS NOT NULL)  
  --               AND ClientContactName LIKE '%' + @SearchString + '%' )   
  --   OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1)))  
  -- AND (((@InActive > 0) AND (1 = 1))  
  --                  OR ((@InActive = 0) AND (CCT.IsActive = 1)))  
     WHERE CCT.CompanyID=@CompanyID   
   AND CCT.ClientID = ISNULL(@ClientID,CCT.clientID)  
   AND ((@IsClientActive=0 AND 1=1) OR (@IsClientActive=1 AND CM.IsActive=1))  
   AND (
        (@SearchString IS NOT NULL AND @SearchString <> '' AND
            (
                CCT.ClientContactName LIKE '%' + @SearchString + '%'
                OR CCT.Title LIKE '%' + @SearchString + '%'
                OR CCT.Email LIKE '%' + @SearchString + '%'
            )
        )
        OR (@SearchString IS NULL OR @SearchString = '')
     )

    AND (((((@InActive > 0 AND @IsClientActive=0) AND (1 = 1))  
                    OR ((@InActive = 0 AND @IsClientActive=0) AND (CCT.IsActive = 1))))  
   OR (((@InActive > 0 AND @IsClientActive=1) AND (CCT.IsActive = 1))  
                    OR ((@InActive = 0 AND @IsClientActive=1) AND (CCT.IsActive = 1))))  
  ORDER BY  
   CASE   
    WHEN @OrderBy = 'CreatedDate'  
     AND @SortBy = 0  
     THEN CCT.CreatedDate  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'CreatedDate'  
     AND @SortBy = 1  
     THEN CCT.CreatedDate  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ClientName'  
     AND @SortBy = 0  
     THEN CM.ClientName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClientName'  
     AND @SortBy = 1  
     THEN CM.ClientName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ClientContactName'  
     AND @SortBy = 0  
     THEN ClientContactName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClientContactName'  
     AND @SortBy = 1  
     THEN ClientContactName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'Email'  
     AND @SortBy = 0  
     THEN CCT.Email  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'Email'  
     AND @SortBy = 1  
     THEN CCT.Email  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ContactNumber'  
     AND @SortBy = 0  
     THEN ContactNumber  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ContactNumber'  
     AND @SortBy = 1  
     THEN ContactNumber  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'Title'  
     AND @SortBy = 0  
     THEN Title  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'Title'  
     AND @SortBy = 1  
     THEN Title  
    END DESC  
   ,CASE   
    WHEN @OrderBy is null or @OrderBy=''  
     THEN Title  
    END ASC   
  Offset @firstRecord rows  
  FETCH NEXT @pageSize rows ONLY;  
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

