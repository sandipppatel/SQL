CREATE PROCEDURE [Usp_IU_DocuSignClientTxn] 
-- ============================================= 
-- Author:    Vaibhavi Raval 
-- Create date: 27/08/2018 
-- Description:  To save clientuserid and url mapping of docusign 
-- ============================================= 
-- Add the parameters for the stored procedure here 
@ClientUserID   VARCHAR(100) = NULL,
@Name           VARCHAR(50)  = NULL,
@Email          VARCHAR(155) = NULL,
@Url            VARCHAR(255) = NULL,
@EnvelopeId     VARCHAR(155) = NULL,
@RequirementId  INT          = NULL,
@ExpiryDateTime DATETIME     = NULL,
@Subject        VARCHAR(150) = NULL
AS
     BEGIN 
         -- SET NOCOUNT ON added to prevent extra result sets from 
         -- interfering with SELECT statements. 
         SET NOCOUNT ON;
         BEGIN TRY 
             -- Insert statements for procedure here 
             IF(@ClientUserID <> '0'
                AND @ClientUserID IS NOT NULL)
               AND (@Email <> ''
                    OR @Email IS NOT NULL)
               AND @ExpiryDateTime IS NULL
                 BEGIN
                     BEGIN TRANSACTION;
                     INSERT INTO docusignclienttxn
                     (clientuserid,
                      Name,
                      email,
                      recipientsigingurl,
                      EnvelopeId,
                      RequirementID,
				  EnvelopeSubject
                     )
                     VALUES
                     (@ClientUserID,
                      @Name,
                      @Email,
                      @Url,
                      @EnvelopeId,
                      @RequirementId,
				  @Subject
                     );
                     COMMIT TRANSACTION;
                     SELECT IDENT_CURRENT('docusignclienttxn');
                 END;
             ELSE
                 BEGIN
                     UPDATE DocuSignClientTxn
                       SET
                           ExpiryDate = @ExpiryDateTime,
                           IsSent = 1
                     WHERE EnvelopeId = @EnvelopeId;
                     SELECT DocuSignId
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE EnvelopeId = @EnvelopeId;
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC Usperrorhandling;
             SELECT 0;
         END CATCH;
         SET NOCOUNT ON;
     END;

GO

