
CREATE PROCEDURE [Beta_Usp_IU_MediaMasterForTestimonial]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 26-March-2020
-- Description	: Insert or update media master for testimonials 

/*Parameters	: Exec [Beta_Usp_IU_MediaMasterForTestimonial] 
*/

-- =============================================
@MediaMasterID              INT          = 0,
@MediaTypeMasterID          INT          = 0,
@MediaStatusID              INT          = 0,
@Title                      VARCHAR(255) = NULL,
@Description                VARCHAR(MAX) = NULL,
@PostedDate                 DATETIME     = NULL,
@CreatedBy                  INT          = 0,
@IsTestimonialDisplayOnHome BIT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @MediaID INT;
              
             --IF(@IsPressDisplayOnHome = 1)
             --BEGIN
             --UPDATE MediaMaster SET IsPressDisplayOnHome = 0 
             --WHERE IsPressDisplayOnHome = 1 AND MediaTypeMasterID=@MediaTypeMasterID
             --END;

             IF(@Title <> ''
                AND @Title IS NOT NULL
                AND @Description <> ''
                AND @Description IS NOT NULL)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM MediaMaster WITH (NOLOCK)
                           WHERE MediaMasterID = @MediaMasterID
                       ))
                         BEGIN
                             INSERT INTO [dbo].MediaMaster
                             (MediaTypeMasterID,
                              MediaStatusID,
                              Title,
                              Description,
                              MediaURL,
                              PostedDate,
                              CreatedBy,
                              CreatedDate,
                              IsPressDisplayOnHome,
                              IsTestimonialDisplayOnHomePage
                             )
                             VALUES
                             (@MediaTypeMasterID,
                              @MediaStatusID,
                              @Title,
                              @Description,
                              NULL,
                              @PostedDate,
                              @CreatedBy,
                              GETDATE(),
                              0,
                              @IsTestimonialDisplayOnHome
                             );
                             SET @MediaID = IDENT_CURRENT('MediaMaster');
                             --IF(@MediaID > 0)
                             --    BEGIN
                             --        UPDATE MediaMaster
                             --          SET
                             --              SortId = @MediaID
                             --        WHERE MediaMasterID = @MediaID;--@MediaMasterID;
                             --      END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].MediaMaster
                               SET
                                   MediaTypeMasterID = @MediaTypeMasterID,
                                   MediaStatusID = @MediaStatusID,
                                   Title = @Title,
                                   Description = @Description,
                                   MediaURL = NULL,
                                   PostedDate = @PostedDate,
                                   ModifiedDate = GETDATE(),
                                   ModifiedBy = @CreatedBy,
                                   IsTestimonialDisplayOnHomePage = @IsTestimonialDisplayOnHome
                             WHERE MediaMasterID = @MediaMasterID;
                             SET @MediaID = @MediaMasterID;
                         END;
                 END;
             SELECT @MediaID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

