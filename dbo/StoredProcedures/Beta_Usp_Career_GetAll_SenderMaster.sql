CREATE PROCEDURE [Beta_Usp_Career_GetAll_SenderMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 4th June 2020
-- Description	: Get All Record of dbo.SenderMaster
--Parameters	: Exec [Beta_Usp_Career_GetAll_SenderMaster] 
-- =============================================

@PageNo   INT = 1,
@PageSize INT = 10
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             SELECT SM.SenderID,
                    SM.SMTPID,
                    SM.SenderName,
                    SM.SenderEmail,
                    SM.Password,
                    SM.IsConfirmed,
                    SM.IsActive,
                    SMTP.ServerName,
                    CASE
                        WHEN SM.IsActive = 1
                        THEN 'Active'
                        WHEN SM.IsActive = 0
                        THEN 'Inactive'
                    END SenderStatus,
             (
                 SELECT DisplayUserName
                 FROM UserMaster WITH (NOLOCK)
                 WHERE UserID = ISNULL(SM.ModifiedBy, SM.CreatedBy)
             ) AS CreatedOrModifiedByName,
                    ISNULL(SM.ModifiedDate, SM.CreatedDate) AS CreatedOrModifiedDate,
                    COUNT(0) OVER() AS TotalCount
             FROM SenderMaster SM WITH (NOLOCK)
                  INNER JOIN SMTPMaster SMTP WITH (NOLOCK) ON SMTP.SMTPID = SM.SMTPID
             ORDER BY SM.CreatedDate DESC
             OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

