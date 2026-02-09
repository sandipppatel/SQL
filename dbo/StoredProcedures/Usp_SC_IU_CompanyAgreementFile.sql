
CREATE PROCEDURE[Usp_SC_IU_CompanyAgreementFile]
-- ===============================================
-- Author:		Shailesh Desai
-- Create date: 04/June/2021
-- Description:	Company Agreement File
-- ===============================================
-- Add the parameters for the stored procedure here

@CompanyID INT            = 0,
@AttachmentName VARCHAR(250)   = NULL,
@AttachedDocument VARBINARY(MAX) = NULL,
@DocumentExtension VARCHAR(250)   = NULL,
@DocumentType VARCHAR(250)   = NULL,
@TermsAndCondsFileVersionID INT = 0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
            DECLARE @ID INT= 0;           
            IF
            (
                NOT EXISTS
                (
                    SELECT 1
                    FROM [dbo].CompanyAgreementFile WITH (NOLOCK)
                    WHERE CompanyID = @CompanyID                        
                )
            )
                BEGIN
                    INSERT INTO [dbo].[CompanyAgreementFile]
                    (
                        CompanyID,
                        AttachmentName,
                        AttachedDocument,
                        DocumentExtension,
                        DocumentType,
                        CreatedModifiedDate,
						TermsAndCondsFileVersionID
                    )
                    VALUES
                    (
                        @CompanyID,
                        @AttachmentName,
                        @AttachedDocument,
                        @DocumentExtension,
                        @DocumentType,
                        GETDATE(),
						@TermsAndCondsFileVersionID
                    );
                    SELECT @ID = IDENT_CURRENT('CompanyAgreementFile');
                END;
            ELSE
                BEGIN                   
                            UPDATE [dbo].[CompanyAgreementFile]
                            SET                                
                                AttachmentName = @AttachmentName,
                                AttachedDocument = @AttachedDocument,
                                DocumentExtension = @DocumentExtension,
                                DocumentType = @DocumentType,
								CreatedModifiedDate = GETDATE(),
								TermsAndCondsFileVersionID = @TermsAndCondsFileVersionID
                            WHERE CompanyID = @CompanyID                                
                        
                    SET @ID = @CompanyID;
					SELECT @ID
                END;
            
            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH            
            EXEC uspErrorHandling;
        END CATCH;
    END;

GO

