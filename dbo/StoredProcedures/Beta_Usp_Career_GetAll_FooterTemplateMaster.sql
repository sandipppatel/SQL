CREATE PROCEDURE [Beta_Usp_Career_GetAll_FooterTemplateMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 1st June 2020
-- Description	: Get All Record of dbo.FooterTemplateMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_FooterTemplateMaster] 
-- =============================================

@PageNo   INT = 1,
@PageSize INT = 10
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             SELECT FooterTemplateID,
                    FooterTemplateName,
                    FooterTemplate,
                    IsActive,
                    CASE
                        WHEN IsActive = 1
                        THEN 'Active'
                        WHEN IsActive = 0
                        THEN 'Inactive'
                    END FooterTemplateStatus,
             (
                 SELECT DisplayUserName
                 FROM UserMaster WITH (NOLOCK)
                 WHERE UserID = ISNULL(ModifiedBy, CreatedBy)
             ) AS CreatedOrModifiedByName,
                    ISNULL(ModifiedDate, CreatedDate) AS CreatedOrModifiedDate,
                    COUNT(0) OVER() AS TotalCount
             FROM FooterTemplateMaster WITH (NOLOCK)
             ORDER BY CreatedDate DESC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

