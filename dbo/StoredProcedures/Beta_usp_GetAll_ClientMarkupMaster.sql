CREATE PROCEDURE  [Beta_usp_GetAll_ClientMarkupMaster]    
 -- =============================================    
 --Author  : SWETA RANA    
 --Created On : 7-1-2019    
 --Description : Get All Record of dbo.ClientMarkupMaster    
 --Parameters : Exec [Beta_usp_GetAll_ClientMarkupMaster] 1,26,1    

-- select top 5 * from ClientMarkupMaster where IsActive = 0
 -- =============================================    
 -- =============================================            
-- Change history             
-- SR.NO     Change Date           Changed By          Reason       
-- 1   16-Sep-2025   Aravindhan   Decimal precision for Bil rate max and min changed from 8 to 12  
-- 2   18-Sep-2025   Aravindhan   SearchText criteria included with status date and created by 
          
-- =============================================        
 @CompanyID TINYINT=NULL    
 ,@ClientID INT = 0     
 ,@IsShowInActive BIT = 0    
 ,@PageNo INT = 1    
 ,@PageSize INT = 10    
 ,@SearchString VARCHAR(100) = NULL    
 ,@OrderBy VARCHAR(50) = 'MarkupID'    
 ,@SortBy BIT = 0 --Asc=0 ,desc=1    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  DECLARE @currency Nvarchar(20) = '$';    
    
  IF @CompanyID = 13    
   BEGIN    
    SET @currency = '£';    
   END    
  ELSE IF @CompanyID = 12    
   BEGIN    
    SET @currency = '€';    
   END    
  ELSE    
   BEGIN    
    SET @currency = '$';    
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
    FROM ClientMarkupMaster CCT WITH (NOLOCK)    
     WHERE CCT.CompanyID=@CompanyID     
      AND ClientID = ISNULL(@ClientID,clientID)    
        
   END    
      
  IF(@PageSize=0)    
   SET @PageSize=1    
    
  SELECT MarkupID    
   ,CMM.MarkupID    
   ,CTM.MarkupTypeText    
   ,ClientID    
   ,CMM.ConditionID    
   ,ClientID    
   ,ISNULL(UM.DisplayUserName,'') as UserName    
   ,CONVERT(VARCHAR(12), CMM.CreatedDate, 101) AS CreatedDate    
   ,MarkupText=CASE WHEN CMM.ConditionID =1  THEN  -- 1 --Below    
        'For Every ' +    
       CASE WHEN CTM.MarkupTypeID =4 THEN     
        ' Bill Rate '+CM.ConditionText+ ' ' + @currency + convert(varchar,convert(decimal(12,2),CMM.BillRateMin))     
         WHEN CTM.MarkupTypeID = 1  THEN     
        CTM.MarkupTypeText + ' Of Type ' + CTYM.ContractTypeText + ' AND Bill Rate ' + CM.ConditionText+ ' ' + @currency + convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        WHEN  CTM.MarkupTypeID = 2 THEN    
        CTM.MarkupTypeText + ' ' + JTM.JobTitleText + ' AND Bill Rate '  + CM.ConditionText + ' ' + @currency + convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        WHEN CTM.MarkupTypeID = 3  THEN     
        CTM.MarkupTypeText + ' ' + CATM.CategoryName  +  ' AND Bill Rate '  + CM.ConditionText+' ' + @currency + convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
         WHEN CTM.MarkupTypeID = 5  THEN     
        CTM.MarkupTypeText  + ' AND Bill Rate '  + CM.ConditionText+ ' ' + @currency + convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        END    
    WHEN CMM.ConditionID =2  THEN -- 2 Between    
         'For Every ' +    
       CASE WHEN CTM.MarkupTypeID =4 THEN     
        ' Bill Rate '+CM.ConditionText+ ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin)) +  ' AND Bill Rate '+ @currency +convert(varchar,convert(decimal(12,2),CMM.BillRateMax))    
         WHEN CTM.MarkupTypeID = 1  THEN     
        CTM.MarkupTypeText + ' Of Type ' + CTYM.ContractTypeText + ' AND Bill Rate ' + CM.ConditionText + ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin)) +' AND Bill Rate '+ @currency+convert(varchar,convert(decimal(12,2),CMM.BillRateMax))    
        WHEN  CTM.MarkupTypeID = 2 THEN    
        CTM.MarkupTypeText + ' ' + JTM.JobTitleText + ' AND Bill Rate '  + CM.ConditionText + ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin)) + ' AND Bill Rate '+ @currency+convert(varchar,convert(decimal(12,2),CMM.BillRateMax))    
        WHEN CTM.MarkupTypeID = 3  THEN     
        CTM.MarkupTypeText + ' ' + CATM.CategoryName + ' AND Bill Rate '  + CM.ConditionText+ ' ' +@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin)) + ' AND Bill Rate '+ @currency+convert(varchar,convert(decimal(12,2),CMM.BillRateMax))   
 
        WHEN CTM.MarkupTypeID = 5  THEN     
        CTM.MarkupTypeText  + 'AND Bill Rate '  + CM.ConditionText +@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin)) + ' AND Bill Rate '+ @currency+convert(varchar,convert(decimal(12,2),CMM.BillRateMax))    
        END    
    
    WHEN CMM.ConditionID =3  THEN  -- 3 --Greater    
        'For Every ' +    
       CASE WHEN CTM.MarkupTypeID =4 THEN     
        ' Bill Rate '+CM.ConditionText+ ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))     
         WHEN CTM.MarkupTypeID = 1  THEN     
        CTM.MarkupTypeText + ' Of Type ' + CTYM.ContractTypeText + ' AND Bill Rate ' + CM.ConditionText + ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        WHEN  CTM.MarkupTypeID = 2 THEN    
        CTM.MarkupTypeText + ' ' + JTM.JobTitleText + ' AND Bill Rate '  + CM.ConditionText+ ' ' +@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        WHEN CTM.MarkupTypeID = 3  THEN     
        CTM.MarkupTypeText + ' ' + CATM.CategoryName +  ' AND Bill Rate '  + CM.ConditionText + ' '+@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
         WHEN CTM.MarkupTypeID = 5  THEN     
        CTM.MarkupTypeText + ' AND Bill Rate '  + CM.ConditionText + ' ' +@currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))    
        END     
    WHEN CMM.ConditionID =0 THEN    
     'For Every ' +    
      CASE WHEN CTM.MarkupTypeID =4 THEN      
    ' Bill Rate ' + @currency+ convert(varchar,convert(decimal(12,2),CMM.BillRateMin))     
    WHEN CTM.MarkupTypeID = 1  THEN     
    CTM.MarkupTypeText + ' Of Type ' + CTYM.ContractTypeText     
    WHEN CTM.MarkupTypeID = 2 THEN    
    CTM.MarkupTypeText + ' ' + JTM.JobTitleText     
     WHEN CTM.MarkupTypeID = 3  THEN     
      CTM.MarkupTypeText + ' ' + CATM.CategoryName     
    WHEN CTM.MarkupTypeID = 5  THEN     
      CTM.MarkupTypeText     
   END    
  END     
  ,MarkupAmount        
  ,CMM.IsActive    
  ,COUNT(MarkupID) OVER() AS TotalCount    
        
  FROM ClientMarkupMaster CMM WITH (NOLOCK)     
  LEFT JOIN ConditionMaster CM WITH(NOLOCK)    
    ON CMM.ConditionID=CM.ConditionID     
  LEFT JOIN ClientMarkupTypeMaster CTM WITH(NOLOCK)    
    ON CMM.MarkupTypeID=CTM.MarkupTypeID    
  LEFT JOIN CategoryMaster CATM WITH (NOLOCK) ON (CATM.CategoryID = CMM.MarkupAppliedOnID AND CMM.MarkupTypeID=3)    
  LEFT JOIN ContractTypeMaster CTYM WITH (NOLOCK) ON (CTYM.ContractTypeID=CMM.MarkupAppliedOnID AND CMM.MarkupTypeID=1)    
  LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON (JTM.JobTitleID=CMM.MarkupAppliedOnID AND CMM.MarkupTypeID=2)    
  LEFT JOIN UserMaster UM WITH (NOLOCK) ON CMM.CreatedBy=UM.UserID    
  WHERE CMM.CompanyID=@CompanyID AND ClientID=@ClientID    
  AND (((@SearchString <> '' AND @SearchString IS NOT NULL)    
                 AND ((CTM.MarkupTypeText LIKE '%' + @SearchString + '%' )     
        OR (CTYM.ContractTypeText LIKE '%' + @SearchString + '%')    
        OR (JTM.JobTitleText  LIKE '%' + @SearchString + '%' )    
        OR (CATM.CategoryName   LIKE '%' + @SearchString + '%')    
        OR (CMM.BillRateMin  LIKE '%' + @SearchString + '%' )    
        OR (CMM.BillRateMax  LIKE '%' + @SearchString + '%' )
		OR (UM.DisplayUserName  LIKE '%' + @SearchString + '%' )
		OR (LOWER(@SearchString) = 'active' AND CMM.IsActive = 1) 
        OR (LOWER(@SearchString) = 'inactive' AND CMM.IsActive = 0)
        OR (TRY_CONVERT(DATE, @SearchString, 101) IS NOT NULL 
            AND CAST(CMM.CreatedDate AS DATE) = TRY_CONVERT(DATE, @SearchString, 101))
       )
		  
     OR ((@SearchString IS NULL OR  @SearchString = '' ) AND (1 = 1))))    
  AND (((@IsShowInActive > 0) AND (1 = 1))    
                    OR ((@IsShowInActive = 0) AND (CMM.IsActive = 1)))    
  ORDER BY CASE     
    WHEN @OrderBy = 'MarkupID'    
     AND @SortBy = 0    
     THEN MarkupID    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'MarkupID'    
     AND @SortBy = 1    
     THEN MarkupID    
    END DESC    
    
    Offset @firstRecord rows    
  FETCH NEXT @pageSize rows ONLY;    
    
   SET NOCOUNT OFF    
       
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

