          
        
            
CREATE PROCEDURE [Beta_usp_GetAll_ClientMaster]            
 -- =============================================            
 -- Author  : HARESH KYADA            
 -- Create date : 22-Jan-16            
 -- Description : Get All Record of dbo.ClientMaster            
 --Parameters : Exec [Beta_usp_GetAll_ClientMaster] 1, 1,10, 'Abbott India','ClientName', 0, 0             
 --Updated By: Srishti Gaur            
 --Date  : 10/1/2024            
 --Desc  : Added a column ClientPortalName           
 -- =============================================           
 --Change History         
 --Sr No     Name        Date               Change        
 --1    Sunil Jadhav   09 April 2025      Added where condition to select only active Clients        
 --2    Aravindhan     28 Aug  2025       removed deactive condition from where clause        
     
      
  -- =============================================         
 @CompanyID TINYINT=NULL            
 ,@PageNo INT = 1            
 ,@PageSize INT = 0            
 ,@SearchString VARCHAR(100) = NULL            
 ,@OrderBy VARCHAR(50) = 'ClientName'            
 ,@SortBy BIT = 0 --Asc=0 ,desc=1             
 ,@ClientMaturityID INT = 0    
 ,@IncludeInactive BIT = 0  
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
                ,CM.IsActive            
                ,Active=case when CM.IsActive=1 then 'Active' else 'Deactive' END            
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
     ,AM.FullAddress            
    ,CONVERT(VARCHAR(12), CM.CreatedDate, 101) AS CreatedDate             
    ,users.BusinessDevelopmentManager          
   ,users.AccountManager          
   ,users.TeamLead          
   ,users.RangamCares               
    ,users.AccountManagerID            
    ,users.SDMID            
    ,CM.ClientTypeID            
    ,CTM.ClientType            
    ,ISNULL(CM.ShortName,'') as ShortName            
    ,PCM.PriorityCategoryID            
    ,PCM.PriorityCategoryName            
    ,CM.MspMasterID            
    ,MSP.MSPName as MSPName           
   ,CPM.ClientPortalName as ClientPortalName          
              FROM ClientMaster CM WITH (NOLOCK)             
     LEFT JOIN (          
  select ch.clientID ,CH.AccountManagerID,SDMID          
  ,Row_Number() over( partition by ClientID order by clientID ASC)RowNum           
  ,BusinessDevelopmentManager=BDM.DisplayUserName          
  ,AccountManager=AM.DisplayUserName          
  ,TeamLead=TL.DisplayUserName          
  ,RangamCares=Rcares.DisplayUserName          
     from ClientHolding CH WITH (NOLOCK)          
  LEFT JOIN UserMaster BDM WITH (NOLOCK) ON BDM.UserID= CH.BusinessDevelopmentManagerID          
  LEFT JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID= CH.AccountManagerID          
  LEFT JOIN UserMaster TL WITH (NOLOCK) ON TL.UserID= CH.TeamLeadID            
     LEFT JOIN UserMaster Rcares WITH (NOLOCK) ON Rcares.UserID= CH.RangamCareID                 
  )          
    users on users.clientID=CM.ClientID and rownum=1          
     LEFT JOIN ClientAddressTxn CAT WITH (NOLOCK) ON CAT.ClientID = CM.ClientID            
     LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.AddressID=CAT.AddressID            
     LEFT JOIN ClientTypeMaster CTM WITH (NOLOCK) ON CTM.ClientTypeID=CM.ClientTypeID              
     LEFT JOIN PriorityCategoryMaster PCM WITH (NOLOCK) ON PCM.PriorityCategoryID=CM.PriorityCategoryID            
     LEFT JOIN MSPMaster MSP WITH(NOLOCK) ON CM.MSPMasterID=MSP.MSPMasterID            
     LEFT JOIN ClientPortalMaster CPM WITH(NOLOCK) ON CPM.ClientPortalID=CM.ClientPortalID              
     WHERE cm.CompanyID=@CompanyID             
          
              )            
              select  ClientID            
    ,ClientName            
                ,cte.CompanyID            
                ,Email            
                ,Mobile            
                ,Office            
                ,Fax            
                ,IsDisplayCareerPage            
                ,IsActive            
                ,Active             
                ,ClientAccountTypeID            
                ,IsSubmissionConfirmationRequired            
                ,CoolingOffPeriod            
    ,DrugTestCheckUrl            
    ,BackGroundCheckUrl            
                ,Category                
    ,FullAddress            
    ,BusinessDevelopmentManager            
    ,AccountManager            
    ,TeamLead            
    ,RangamCares            
    ,CreatedDate                  
    ,AccountManagerID            
    ,CM.MaturityText            
    ,ClientTypeID            
    ,ISNULL(ClientType,'--') as ClientType            
    ,ISNULL(ShortName,'') as ShortName            
    ,PriorityCategoryID            
    ,PriorityCategoryName            
    ,MSPName            
 ,ClientPortalName          
    ,COUNT(0) OVER () AS TotalCount             
     FROM cte left join ClientMaturity CM WITH (NOLOCK)  ON cte.Category = CM.MaturityValue           
  --WHERE Active <> 'Deactive'      
  WHERE (@IncludeInactive = 1 OR Active <> 'Deactive')  
            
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

