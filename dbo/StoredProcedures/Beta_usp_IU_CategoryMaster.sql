CREATE PROCEDURE [Beta_usp_IU_CategoryMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update CategoryMaster for individual 
-- Parameters	: Exec [Beta_usp_IU_CategoryMaster] @CategoryID=1,@CategoryName='IT'
-- =============================================
@CategoryID   INT          = 0,
@CategoryName VARCHAR(100) = NULL,
@CompanyID    TINYINT      = NULL
,@ClubID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
			 IF @ClubID=0
				SET @ClubID=NULL
             IF(@CategoryName <> ''
                AND @CategoryName IS NOT NULL)
                 BEGIN
                     DECLARE @ShortName VARCHAR(100)= NULL; --Apeksha;25-Aug-2020;Add ShortName for CategoryList on Job listing page in Filter by Industries
                     SET @ShortName = LOWER(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@CategoryName, ' ', ''), '/', ''), '-', ''), ')', ''), '(', ''));
                     IF(@CategoryID = 0
                        OR NOT EXISTS
                       (
                           SELECT 1
                           FROM CategoryMaster
                           WHERE CategoryID = @CategoryID
                       ))
                         BEGIN
                             INSERT INTO [dbo].CategoryMaster
                             (CategoryName,
                              CompanyID,
                              CategoryShortName,
							  ClubID
                             )
                             VALUES
                             (RTRIM(LTRIM(@CategoryName)),
                              @CompanyID,
                              RTRIM(LTRIM(@ShortName))
							  ,@ClubID
                             );
                             SET @ID = IDENT_CURRENT('CategoryMaster');
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].CategoryMaster
                               SET
                                   CategoryName = RTRIM(LTRIM(@CategoryName)),
                                   CompanyID = @CompanyID,
                                   CategoryShortName = RTRIM(LTRIM(@ShortName))
								   ,ClubID=@ClubID
                             WHERE CategoryID = @CategoryID;
                             SET @ID = @CategoryID;
                         END;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

