
CREATE PROCEDURE [dbo].[Usp_IU_RequirementPointOfContatTxn]   
-- Author  : Aravindhan. R  
-- Create date :  07-May-2025
-- Description : Insert/update RequirementPointOfContatTxn  
  
  
@ClientHiringManagerID     INT          = NULL,  
@RequirementID             INT          = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
                 IF @ClientHiringManagerID IS NULL OR @ClientHiringManagerID = 0  
                 BEGIN  
     SET @ClientHiringManagerID = NULL;  
     END  
  
                     IF NOT EXISTS  
                     (   
                         SELECT 1  
                         FROM RequirementPointOfContatTxn WITH (NOLOCK)  
                         WHERE RequirementID = @RequirementID  
                     )  
                        BEGIN  
                            INSERT INTO RequirementPointOfContatTxn  
                            (ClientHiringManagerID,  
                             ModifiedDate,  
                             RequirementID  
                            )  
                            VALUES  
                            (@ClientHiringManagerID,  
                             GETDATE(),  
                             @RequirementID  
                            );  
                END;  
                     ELSE  
        BEGIN  
                             UPDATE RequirementPointOfContatTxn  
                               SET  
                                   ModifiedDate = GETDATE(),  
                                   ClientHiringManagerID = @ClientHiringManagerID  
                             WHERE RequirementID = @RequirementID;  
     END  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

