CREATE PROCEDURE [Beta_usp_IU_PriorityCategoryMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update CategoryMaster for individual 
-- Parameters	: Exec [Beta_usp_IU_PriorityCategoryMaster] @CategoryID=1,@CategoryName='IT'
-- =============================================
@PriorityCategoryID   INT          = 0,
@PriorityCategoryName VARCHAR(100) = NULL,
@CompanyID    TINYINT      = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
			 IF(@PriorityCategoryName <> ''
                AND @PriorityCategoryName IS NOT NULL)
                 BEGIN
                     IF(@PriorityCategoryID = 0
                        OR NOT EXISTS
                       (
                           SELECT 1
                           FROM PriorityCategoryMaster WITH(NOLOCK)
                           WHERE PriorityCategoryID = @PriorityCategoryID
                       ))
                         BEGIN
                             INSERT INTO [dbo].PriorityCategoryMaster
                             (PriorityCategoryName,
                              CompanyID                              
                             )
                             VALUES(RTRIM(LTRIM(@PriorityCategoryName)),
                              @CompanyID                                                           );
                             SET @ID = IDENT_CURRENT('PriorityCategoryMaster');
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].PriorityCategoryMaster
                               SET
                                   PriorityCategoryName = RTRIM(LTRIM(@PriorityCategoryName)),
                                   CompanyID = @CompanyID
                             WHERE PriorityCategoryID = @PriorityCategoryID;
                             SET @ID = @PriorityCategoryID
                         END;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

