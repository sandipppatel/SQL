CREATE PROCEDURE [Beta_Usp_IU_COVID19PagesMaster]
-- =============================================
-- Author: Bhavesh Rabari
-- Create date	: 26-May-2020
-- Description	: Insert or update Pages for COVID19 

/*Parameters	: Exec [Beta_Usp_IU_COVID19PagesMaster] 
*/

-- =============================================
@PageID          INT          = 0,
@PageTitle       VARCHAR(250) = NULL,
@PageContent VARCHAR(MAX) = NULL,
@PageStatus        INT     = 0,
@CreatedBy       int         = 0

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PageTitle <> ''
                AND @PageTitle IS NOT NULL
                AND @PageContent <> ''
                AND @PageContent IS NOT NULL
                )
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM COVID19PagesMaster WITH (NOLOCK)
                           WHERE PageID = @PageID
                       ))
                         BEGIN
                             INSERT INTO [dbo].COVID19PagesMaster
                             (PageTitle,
                              PageContent,
						PageStatus,
                              CreatedBy,
                              CreatedDate
                             )
                             VALUES
                             (
					    @PageTitle,
					    @PageContent,
					    @PageStatus,
                             @CreatedBy,
                             GETDATE()
                             );
                             SET @PageID = IDENT_CURRENT('COVID19PagesMaster');
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].COVID19PagesMaster
                               SET
                                   PageTitle = @PageTitle,
                                   PageContent=  @PageContent,
							PageStatus=@PageStatus,
                                   ModifiedBy = @CreatedBy,
                                   ModifiedDate = GETDATE()
                             WHERE PageID= @PageID;
                         END;
                 END;
             SELECT @PageID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

