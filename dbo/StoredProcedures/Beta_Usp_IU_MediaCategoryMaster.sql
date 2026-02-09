
CREATE PROCEDURE [Beta_Usp_IU_MediaCategoryMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 07-Aug-2019
-- Description	: Insert or update media category master
/*Parameters	: Exec [Beta_Usp_IU_MediaCategoryMaster] 
*/

-- =============================================
@MediaCategoryID        INT          = 0,
@CategoryName			VARCHAR(255) = NULL,
@CategoryURL			VARCHAR(250) = NULL,
@IsActive		    	 BIT           = 0,
@CreatedBy				INT			=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @CategoryID INT;
             
             IF(@CategoryName <> ''
                AND @CategoryName IS NOT NULL
                AND @CategoryURL <> ''
                AND @CategoryURL IS NOT NULL)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM MediaCategoryMaster WITH (NOLOCK)
                           WHERE MediaCategoryID = @MediaCategoryID
                       ))
                         BEGIN
                             INSERT INTO [dbo].MediaCategoryMaster
                             (CategoryName,
							  CategoryURL,
							  IsActive,
                              CreatedBy,
                              CreatedDate
                             )
                             VALUES
                             (@CategoryName,
							 @CategoryURL,
							 --(CASE WHEN RIGHT(RTRIM(@CategoryURL), 1) IN ('/') 
							 -- THEN RTRIM(@CategoryURL) ELSE RTRIM(@CategoryURL) + '/' END),
							  @IsActive,
                              @CreatedBy,
							  GETDATE()
                             );
                             SET @CategoryID = IDENT_CURRENT('MediaCategoryMaster');
                           
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].MediaCategoryMaster
                               SET
                                   CategoryName = @CategoryName,
								 --  CategoryURL = CASE WHEN RIGHT(RTRIM(@CategoryURL), 1) IN ('/') 
									--THEN RTRIM(@CategoryURL) ELSE RTRIM(@CategoryURL) + '/' END,
                                   CategoryURL = @CategoryURL,
                                   IsActive = @IsActive,
								   ModifiedDate = GETDATE(),
                                   ModifiedBy = @CreatedBy
                              WHERE MediaCategoryID = @MediaCategoryID;
                             SET @CategoryID = @MediaCategoryID;
                         END;
                 END;
             SELECT @CategoryID ;
		 SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

