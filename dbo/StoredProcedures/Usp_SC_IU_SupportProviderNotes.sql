
CREATE PROCEDURE[Usp_SC_IU_SupportProviderNotes]  
-- =============================================  
-- Author: Ravisha 
-- Create date : 14 Oct 2024
-- Description : Insert or update SupportProvider Notes for individual   
-- Parameters : Exec [Usp_IU_SupportProviderNotes]   
-- =============================================  
@SupportProviderNotesID      INT          = 0,  
@SupportProviderID           INT          = 0,  
@Notes               VARCHAR(MAX) = '',  
@CreatedBy           INT          = 0,  
@SupportProviderContactTxnID INT          = 0  
AS  
     BEGIN 
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @ID INT= 0;  
             IF @SupportProviderID IS NOT NULL  
                AND @SupportProviderID <> 0  
                 BEGIN  
                     IF(NOT EXISTS  
                       (  
                           SELECT 1  
                           FROM SupportProviderNotes WITH (NOLOCK)  
                           WHERE SupportProviderNotesID = @SupportProviderNotesID  
                                 AND SupportProviderID = @SupportProviderID  
                       ))  
                         BEGIN  
                             INSERT INTO [dbo].SupportProviderNotes  
                             (SupportProviderID,  
                              Notes,  
                              CreatedBy,  
                              CreatedDate,  
                              SupportProviderContactTxnID  
                             )  
                             VALUES  
                             (@SupportProviderID,  
                              RTRIM(LTRIM(ISNULL(@Notes, ''))),  
                              @CreatedBy,  
                              GETDATE(),  
                              @SupportProviderContactTxnID  
                             );  
                             SET @ID = IDENT_CURRENT('SupportProviderNotes');  
                         END;  
                     ELSE  
                         BEGIN  
                             UPDATE [dbo].SupportProviderNotes  
                               SET  
                                   SupportProviderID = @SupportProviderID,  
                                   Notes = RTRIM(LTRIM(ISNULL(@Notes, ''))),  
                                   CreatedBy = @CreatedBy,  
                                   CreatedDate = GETDATE()  
                             WHERE SupportProviderNotesID = @SupportProviderNotesID  
                                   OR SupportProviderContactTxnID = @SupportProviderContactTxnID;  
                             SET @ID = @SupportProviderNotesID;  
                         END;  
                 END;  
             SELECT @ID AS SupportProviderNotesID;  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

