CREATE PROCEDURE [dbo].[Usp_IU_TSCProfile]        
-- =============================================        
-- Author:  Vaibhavi Raval        
-- Create date: 12/07/2018        
-- Description: To insert TSC Profile        
-- Update: By Vaibhavi on 10 Apr 2020 - to fix error when no candidate exists, then also try to get id to insert data        
-- =============================================        
-- Add the parameters for the stored procedure here        
-- Updated by Brijesh dated: 29-jan-2024 - added column names in insert query to avoid errors        
@Email      VARCHAR(100) = NULL,        
@TSCProfile VARCHAR(400) = NULL        
AS        
     BEGIN        
         -- SET NOCOUNT ON added to prevent extra result sets from        
         -- interfering with SELECT statements.        
         BEGIN TRY        
             BEGIN TRANSACTION;        
             SET NOCOUNT ON;        
             -- Insert statements for procedure here         
             DECLARE @CID INT= 0;        
             IF @Email IS NOT NULL        
                AND @Email <> ''        
                AND EXISTS        
             (        
                 SELECT 1        
                 FROM TalentArbor.dbo.CandidateMaster WITH (NOLOCK)        
                 WHERE Email = @Email        
             )        
                 BEGIN        
                     SET @CID =        
                     (        
                         SELECT Top 1 ISNULL(CandidateID, 0)        
                         FROM TalentArbor.dbo.CandidateMaster WITH (NOLOCK)        
                         WHERE Email = @Email        
                     );        
                 END;        
             IF @CID > 0        
                AND NOT EXISTS        
             (        
                 SELECT 1        
                 FROM TalentArbor.dbo.TSCProfile WITH (NOLOCK)        
                 WHERE CandidateID = @CID        
             )        
                 BEGIN        
				INSERT INTO TalentArbor.dbo.TSCProfile (TSCProfileUrl,CandidateID)        
                     VALUES        
                     (@TSCProfile,        
                      @CID        
                     );        
                 END;        
             SET NOCOUNT OFF;        
             COMMIT TRANSACTION;        
         END TRY        
         BEGIN CATCH        
             IF @@TRANCOUNT > 0        
                 ROLLBACK TRANSACTION;        
             EXEC dbo.uspErrorHandling;        
         END CATCH;        
     END;

GO

