CREATE PROCEDURE [Usp_GetAll_ClientMaster]  
 -- =============================================  
 -- Author  : HARESH KYADA  
 -- Create date : 22-Jan-16  
 -- Description : Get All Record of dbo.ClientMaster  
 --Parameters : Exec [Usp_GetAll_ClientMaster] 1, 20, '','ClientName', 0, 2
 
 --Srno.				UpdateBy			UpdatedOn			Comment
 --1.					Brijesh					17-Jan-2025		Added new params after @ClientMaturityID as per SA
 -- =============================================  
 @PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'ClientName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1   
 ,@ClientMaturityID INT = 0  ,
 @ClientTypeID     INT          = 0,  
@UserID           INT          = 0,  
@From             DATETIME     = NULL,  
@To               DATETIME     = NULL,  
@Flag             INT          = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
  BEGIN  
   SELECT @PageSize = Count(0)  
   FROM ClientMaster WITH (NOLOCK)  
  END  
  
  DECLARE @firstRecord INT  
  
  --SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  ;with cte  
  as (           
  SELECT CM.ClientID  
                     ,ClientName  
                     ,CM.CompanyID  
                     ,Email  
                     ,Mobile  
                     ,Office  
                     ,Fax  
                     ,IsDisplayCareerPage  
                     ,IsActive  
                     ,Active=case when IsActive=1 then 'Active' else 'Deactive' END  
                     ,ClientAccountTypeID  
                     ,IsSubmissionConfirmationRequired  
                     ,CoolingOffPeriod  
      ,DrugTestCheckUrl  
      ,BackGroundCheckUrl  
                     ,case when DATEDIFF(yyyy,CM.CreatedDate,GetDate())<=1 then   
                                         1   
                                  else   
                                         case when DATEDIFF(yyyy,CM.CreatedDate,GetDate())>1 AND DATEDIFF(yyyy,CM.CreatedDate,GetDate())<=2 then  
                                                2   
                                  else                                       
                                                3   
                                  end   
                            end AS Category      
      ,AM.Address1 + ', ' + AM.Address2 + ', ' + CTM.CityName + ', ' + SM.StateName + ', ' + ZM.Zipcode AS Location  
      ,(Select DisplayUserName From UserMaster UM WITH (NOLOCK) Where UM.UserID = CH.BusinessDevelopmentManagerID) AS BusinessDevelopmentManager  
      ,(Select DisplayUserName From UserMaster UM WITH (NOLOCK) Where UM.UserID = CH.AccountManagerID) AS AccountManager  
      ,(Select DisplayUserName From UserMaster UM WITH (NOLOCK) Where UM.UserID = CH.TeamLeadID) AS TeamLead  
      ,CONVERT(VARCHAR(12), CM.CreatedDate, 101) AS CreatedDate  
              FROM ClientMaster CM WITH (NOLOCK)   
     LEFT JOIN ClientHolding CH WITH (NOLOCK) ON CM.ClientID = CH.ClientID  
     LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.ClientID = CM.ClientID  
     LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CAT.AddressID  
     LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID=AM.ZIPCodeID  
     LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID=ZM.CityID  
     LEFT JOIN StateMaster SM WITH (NOLOCK) ON CTM.StateID=SM.StateID  
              )  
  
              select *,CM.MaturityText ,COUNT(0) OVER () AS TotalCount from cte left join ClientMaturity CM ON cte.Category = CM.MaturityValue   
              WHERE   
                     (((@SearchString <> '' AND @SearchString IS NOT NULL)  
                                         AND ClientName LIKE '%' + @SearchString + '%'   
                           )OR ((@SearchString IS NULL OR  @SearchString = '' )  
                                         AND (1 = 1))  
                     )   
                     AND   
                     ((@ClientMaturityID <> 0 AND @ClientMaturityID is not null) AND cte.Category=@ClientMaturityID  
                           OR (@ClientMaturityID = 0 OR @ClientMaturityID IS NULL AND  1 = 1))  
  
  ORDER BY CASE   
    WHEN @OrderBy = 'ClientID'  
     AND @SortBy = 0  
     THEN ClientID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClientID'  
     AND @SortBy = 1  
     THEN ClientID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'ClientName'  
     AND @SortBy = 0  
     THEN ClientName  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'ClientName'  
     AND @SortBy = 1  
     THEN ClientName  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'Email'  
     AND @SortBy = 0  
     THEN Email  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'Email'  
     AND @SortBy = 1  
     THEN Email  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'IsActive'  
     AND @SortBy = 0  
     THEN IsActive  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'IsActive'  
     AND @SortBy = 1  
     THEN IsActive  
    END ASC  
    --Offset @firstRecord rows  
  
  --FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

