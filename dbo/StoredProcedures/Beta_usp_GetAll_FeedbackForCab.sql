CREATE PROCEDURE [Beta_usp_GetAll_FeedbackForCab]    
 -- =============================================    
 -- Author  : Riyaz    
 -- Create date : 27-Jan-16    
 -- Description : Get All Record of dbo.Feedback    
 --Parameters : Exec [Usp_GetAll_FeedbackForCab] 1,10,null,'CreatedDate',0,0,0      
 -- =============================================    
 @PageNo INT = 1    
 ,@PageSize INT = 0    
 ,@SearchString VARCHAR(100) = 'Steve Macwan'    
 ,@OrderBy VARCHAR(50) = 'CreatedDate'    
 ,@SortBy BIT = 0 --Asc=0 ,desc=1    
 ,@SeverityId     INT          = 0,    
  @FeedbackTypeId INT=0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  
  IF (@PageSize = 0)    
   BEGIN    
    SELECT @PageSize = Count(0)    
    FROM Feedback WITH (NOLOCK)    
   END    
    
  DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize    
    
  --For Go live date - next tuesday    
    DECLARE @NextTuesdayID INT;    
    SET @NextTuesdayID = 3; -- Next Tuesday    
  ---------------------------------------    
      
  SELECT F.FeedBackID    
   ,CreateDate=convert(varchar(20),CreateDate,101)    
   ,UM.DisplayUserName    
   ,FM.FeedbackTypeText    
   --,case  when fs.FeedbackStatus is null then 'New'  else fs.FeedbackStatus end as FeedbackStatus    
   --CASE WHEN F.FeedbackStatusID = 1 then 'New'    
   --as FeedbackStatusID,    
   ,FeedbackStatus = (Select FeedbackStatus FROM FeedbackStatus WHERE FeedbackStatusID = (CASE WHEN f.FeedbackStatusID = 1 THEN '2' ELSE f.FeedbackStatusID end ))--F.FeedbackStatusID)    
   ,ra.Implementation    
   ,Ra.Migration    
   ,Ra.RegressionTesting    
   ,Ra.UnitTesting    
   ,F.[Description]    
   ,F.Reason    
   ,F.Implicationofnoaction    
   ,TotalHrs = (ra.Implementation + ra.Migration + ra.RegressionTesting + ra.UnitTesting)       
   ,Ra.RiskAnalysisComment    
   ,ST.SeverityType    
   ,COUNT(0) OVER () AS TotalCount    
   ,ExpectedGoLiveDate = CASE WHEN Ra.ExpectedGoLiveDate is null Or Ra.ExpectedGoLiveDate <> '' THEN     
          CONVERT( VARCHAR(20),Ra.ExpectedGoLiveDate,101)    
         ELSE    
          CONVERT( VARCHAR(20), DATEADD(DAY, (DATEDIFF(DAY, ((@NextTuesdayID + 5) % 7), Ra.ExpectedEndDate) / 7) * 7 + 7, ((@NextTuesdayID + 5) % 7)), 101)            
         END    
  FROM Feedback F WITH (NOLOCK)    
   LEFT JOIN UserMaster UM WITH (NOLOCK)    
    ON UM.UserID=F.CreatedBy    
       
   left join RiskAnalysis Ra with(nolock)    
    on Ra.FeedbackID=f.FeedBackID    
       
   LEFT JOIN FeedbackTypeMaster FM WITH(NOLOCK)    
     ON FM.FeedbackTypeID=F.FeedbackTypeID    
   Left Join FeedbackStatus FS WITH(NOLOCK)    
     ON FS.FeedbackStatusID=Ra.FeedbackStatusID    
    
     Left join SeverityTypeMaster ST with(nolock)    
        on ST.SeverityTypeID=f.SeverityTypeID    
    
          WHERE (  
    (@SearchString IS NOT NULL AND @SearchString <> '' AND (  
        F.Description LIKE '%' + @SearchString + '%' OR  
        UM.DisplayUserName LIKE '%' + @SearchString + '%' OR  
        FM.FeedbackTypeText LIKE '%' + @SearchString + '%' OR  
        ST.SeverityType LIKE '%' + @SearchString + '%'  
    ))   
    OR (@SearchString IS NULL OR @SearchString = '')  
)  
AND (  
    (@FeedbackTypeId IS NULL OR @FeedbackTypeId = 0 OR FM.FeedbackTypeID = @FeedbackTypeId)  
)  
AND (  
    (@SeverityId IS NULL OR @SeverityId = 0 OR ST.SeverityTypeID = @SeverityId)  
)  
AND F.FeedbackTypeID IN (1, 2)      
  ORDER BY CASE     
    WHEN @OrderBy = 'FeedBackID'    
     AND @SortBy = 0    
     THEN F.FeedBackID    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'FeedBackID'    
     AND @SortBy = 1    
     THEN  F.FeedBackID    
    END DESC    
   ,CASE     
    WHEN @OrderBy = 'CreatedDate'    
     AND @SortBy = 0    
     THEN CreateDate    
    END ASC    
   ,CASE     
    WHEN @OrderBy = 'CreatedDate'    
     AND @SortBy = 1    
     THEN CreateDate    
    END DESC    
   --,CASE     
   -- WHEN @OrderBy = 'Status'    
   --  AND @SortBy = 0    
   --  THEN [Status]    
   -- END ASC    
   --,CASE     
   -- WHEN @OrderBy = 'Status'    
   --  AND @SortBy = 1    
   --  THEN [Status]    
   -- END DESC    
    
       
   Offset @firstRecord rows FETCH NEXT @pageSize rows ONLY    
  OPTION (RECOMPILE);    
      
    --Addedd for count matrix    
    ;with q as(    
    
    select  FeedbackTypeText ,Critical , Medium , High ,Low, sum(Critical + Medium + High+Low) as Total,sum(Closed) as Closed  from  (    
    select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType,    
    Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID in (8,9,11) and ftm.FeedbackTypeText = ft.FeedbackTypeText )    
      from Feedback fb inner join FeedbackTypeMaster ft  with(nolock)     
    on ft.FeedbackTypeID=fb.FeedbackTypeID inner join     
    SeverityTypeMaster st  with(nolock)  on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High,Low))as p2    
    Group by FeedbackTypeText ,Critical , Medium , High,Low    
    )    
    
    
    select FeedbackTypeText ,Critical , Medium , High , Low ,sum(Critical + Medium + High +Low) as Total,Closed from  (    
    select fb.FeedbackID,ft.FeedbackTypeText,st.SeverityType,    
   Closed = (Select Count(1) From Feedback F WITH(NOLOCK) inner join FeedbackTypeMaster FTM WITH(NOLOCK) ON FTM.FeedbackTypeID = F.FeedbackTypeID Where FeedbackStatusID in (8,9,11) and ftm.FeedbackTypeText = ft.FeedbackTypeText )    
      from Feedback fb  with(nolock)  inner join FeedbackTypeMaster ft  with(nolock)     
    on ft.FeedbackTypeID=fb.FeedbackTypeID inner join     
    SeverityTypeMaster st  with(nolock)  on st.SeverityTypeID=fb.SeverityTypeID) as p1 pivot (count(feedbackId) for SeverityType in (Critical,Medium,High,Low))as p2    
    Group by FeedbackTypeText ,Critical , Medium , High ,Low, Closed    
    Union all    
     select 'Total' as FeedbackTypeText, isnull(sum(Critical),0) Critical,    
   isnull( SUM(Medium),0) Medium ,    
   isnull(sum(High),0) High,    
   isnull(Sum(Low),0) Low,     
   isnull(sum(Total),0) Total,    
   isnull(SUM(Closed),0) AS Closed      
    from q   
   
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

