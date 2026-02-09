CREATE PROCEDURE [Beta_Usp_IU_COVID19RecentNews]
-- =============================================
-- Author: Bhavesh Rabari
-- Create date	: 14-May-2020
-- Description	: Insert or update Recent News for COVID19 Page 

/*Parameters	: Exec [Beta_Usp_IU_COVID19RecentNews] 
*/

-- =============================================
@NewsID          INT          = 0,
@NewsTitle       VARCHAR(250) = NULL,
@NewsDescription VARCHAR(MAX) = NULL,
@NewsLink VARCHAR(MAX) = NULL,
@CategoryID      INT          = 0,
@NewsDate        DATETIME     = NULL,
@CreatedBy       INT          = 0,
@NewsStatus        int          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@NewsTitle <> ''
                AND @NewsTitle IS NOT NULL
                AND @NewsDescription <> ''
                AND @NewsDescription IS NOT NULL
                AND @NewsDate <> ''
                AND @NewsDate IS NOT NULL)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM COVID19NewsMaster WITH (NOLOCK)
                           WHERE NewsID = @NewsID
                       ))
                         BEGIN
                             INSERT INTO [dbo].COVID19NewsMaster
                             (NewsTitle,
                              NewsDescription,
						NewsLink,
                              CategoryID,
                              NewsDate,
                              NewsStatus,
                              CreatedBy,
                              CreatedDate
                             )
                             VALUES
                             (@NewsTitle,
                              @NewsDescription,
						@NewsLink,
                              @CategoryID,
                              @NewsDate,
                              @NewsStatus,
                              @CreatedBy,
                              GETDATE()
                             );
                             SET @NewsID = IDENT_CURRENT('COVID19NewsMaster');
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].COVID19NewsMaster
                               SET
                                   NewsTitle = @NewsTitle,
                                   NewsDescription = @NewsDescription,
							NewsLink=@NewsLink,
                                   CategoryID = @CategoryID,
                                   NewsDate = @NewsDate,
                                   NewsStatus = @NewsStatus,
                                   ModifiedBy = @CreatedBy,
                                   ModifiedDate = GETDATE()
                             WHERE NewsID = @NewsID;
                         END;
                 END;
             SELECT @NewsID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

