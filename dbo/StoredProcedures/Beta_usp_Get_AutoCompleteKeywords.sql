CREATE PROCEDURE [Beta_usp_Get_AutoCompleteKeywords]
-- =============================================
-- Author		: Kruti 
-- Create date	: 27-Jul-2023
-- Description	: Get All multiselect keywords
-- Parameters	: Exec [Beta_usp_Get_AutoCompleteKeywords] 'Java',1
-- =============================================
@search VARCHAR(100) = NULL
,@CompanyID INT = 1
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             BEGIN 
						 SELECT   JobTitleID as ID,JobTitleText as Name from JobTitlemaster WITH (nolock)
					
                             where CompanyID = @CompanyID and  JobTitleText LIKE @search+'%' ;
                     END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

