CREATE PROCEDURE [Beta_Usp_Career_IU_ContactMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 14th June 2020
-- Description : Insert/update Contact Master
-- =============================================
-- Add the parameters for the stored procedure here	
@ContactID            INT          = 0,
@ContactCreatedTypeID TINYINT      = 0,
@ContactListID        INT          = 0,
@FirstName            VARCHAR(50)  = NULL,
@LastName             VARCHAR(50)  = NULL,
@Email                VARCHAR(255) = NULL,
@Mobile               VARCHAR(15)  = NULL,
@CreatedOrModifiedBy  INT          = 0,
@IsActive             BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@ContactID = 0)
                 BEGIN
                     IF(@Email <> ''
                        AND @Email IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT Email
                                   FROM ContactMaster WITH (NOLOCK)
                                   WHERE Email = @Email
                                         AND ContactListID = @ContactListID
                               ))
                                 BEGIN

                                     INSERT INTO [dbo].[ContactMaster]
                                     ([ContactCreatedTypeID],
                                      [ContactListID],
                                      [FirstName],
                                      [LastName],
                                      [Email],
                                      [Mobile],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive]
                                     )
                                     VALUES
                                     (@ContactCreatedTypeID,
                                      @ContactListID,
                                      @FirstName,
                                      @LastName,
                                      @Email,
                                      @Mobile,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('ContactMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@ContactID > 0
                AND @ContactID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT Email
                        FROM ContactMaster WITH (NOLOCK)
                        WHERE Email = @Email
                              AND ContactID <> @ContactID
                    )))
                 BEGIN
                     UPDATE [dbo].[ContactMaster]
                       SET
                           [ContactCreatedTypeID] = @ContactCreatedTypeID,
                           [ContactListID] = @ContactListID,
                           [FirstName] = @FirstName,
                           [LastName] = @LastName,
                           [Email] = @Email,
                           [Mobile] = @Mobile,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive
                     WHERE ContactID = @ContactID;
                     SET @ID = @ContactID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

