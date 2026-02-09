CREATE PROCEDURE [dbo].[Beta_usp_GetAll_SurveyQuestion]  
 -- =============================================  
 -- Author  : Sandip Patel  
 -- Create date : 26-12-2016  
 -- Description : Get All Record of dbo.SurveyQuestion  
 --Parameters : Exec [Beta_usp_GetAll_SurveyQuestion] 
  
 --Modified: Sweta Rana  
 --Date : 2-11-2018  
 --Reason : Add parameter CompanyID  
  
 --Modified: Sweta Rana  
 --Date : 11-09-2019  
 --Reason : Add parameter IsAttachment To Select  
 -- =============================================  
 @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@SearchString VARCHAR(100) = NULL  
 ,@OrderBy VARCHAR(50) = 'QuestionText'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
 ,@CompanyID tinyint = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  IF (@PageSize = 0)  
   BEGIN  
    SELECT @PageSize = Count(0)      
     FROM dbo.SurveyQuestion SQ WITH(NOLOCK)  
    INNER JOIN SurveyInputTypes SI  WITH(NOLOCK) ON SI.SurveyInputTypeID = SQ.SurveyInputTypeID  
    INNER JOIN [dbo].[SurveyQuestionAction] SQA WITH(NOLOCK)  
      ON SQ.SurveyQuestionID = SQA.SurveyQuestionID  
    --INNER JOIN SurveyTypeMaster AM  WITH(NOLOCK) On AM.SurveyActionID = SQA.ActionID  
   END  
  
  DECLARE @firstRecord INT  
  
  SET @firstRecord = (@pageNo - 1) * @pageSize  
  
  --SELECT SurveyQuestionID  
  -- ,SurveyQuestionID  
  -- ,QuestionText  
  -- ,COUNT(0) OVER () AS TotalCount  
  --FROM SurveyQuestion WITH (NOLOCK)  
   SELECT   
      SQ.SurveyQuestionID,  
    SQ.SurveyInputTypeID,   
    SQ.QuestionText,  
      SQA.ActionID,  
    ActionName= null, --SurveyTypeText,  
    SI.SurveyInputTypeName,  
    SQ.IsAttachment,  
    COUNT(0) OVER () AS TotalCount  
    FROM dbo.SurveyQuestion SQ WITH(NOLOCK)  
   INNER JOIN SurveyInputTypes SI  WITH(NOLOCK)ON SI.SurveyInputTypeID = SQ.SurveyInputTypeID  
   INNER JOIN [dbo].[SurveyQuestionAction] SQA WITH(NOLOCK) ON SQ.SurveyQuestionID = SQA.SurveyQuestionID  
   --INNER JOIN SurveyTypeMaster AM  WITH(NOLOCK) On AM.SurveyActionID = SQA.ActionID  
       
  WHERE (  
    (  
     @SearchString <> ''  
     AND @SearchString IS NOT NULL  
     )  
    AND QuestionText LIKE '%' + @SearchString + '%'  
    )  
   OR (  
    (  
     @SearchString IS NULL  
     OR @SearchString = ''  
     )  
    AND (1 = 1)  
    )  
    AND SQ.CompanyID=@CompanyID  
  ORDER BY CASE   
    WHEN @OrderBy = 'SurveyQuestionID'  
     AND @SortBy = 0  
     THEN SQ.SurveyQuestionID  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'SurveyQuestionID'  
     AND @SortBy = 1  
     THEN SQ.SurveyQuestionID  
    END DESC  
   ,CASE   
    WHEN @OrderBy = 'QuestionText'  
     AND @SortBy = 0  
     THEN QuestionText  
    END ASC  
   ,CASE   
    WHEN @OrderBy = 'QuestionText'  
     AND @SortBy = 1  
     THEN QuestionText  
    END DESC Offset @firstRecord rows  
  
  FETCH NEXT @pageSize rows ONLY  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END  