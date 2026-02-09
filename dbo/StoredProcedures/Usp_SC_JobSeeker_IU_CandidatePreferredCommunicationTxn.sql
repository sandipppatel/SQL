CREATE     PROCEDURE [dbo].[Usp_SC_JobSeeker_IU_CandidatePreferredCommunicationTxn]        
-- =============================================        
-- Author:  Haresh Kyada        
-- Create date: 18 NOV 2022        
-- Description: Update the candidate preferred communication for Job seeker setting page    

-- Suchit  05.11.2025  Reason Added    
-- =============================================        
@CandidateID INT = 0,       
@CandidatePreferredTxn TT_SC_CandidatePreferredCommunicationTxn READONLY        
AS        
BEGIN        
    SET NOCOUNT ON;        
      
    BEGIN TRY        
        IF (@CandidateID > 0)        
        BEGIN        
            DECLARE @CompanyID INT = 1;        
                  
            -- ===========================      
            -- Existing logic for CandidatePreferredCommunicationTxn      
            -- ===========================      
            INSERT INTO CandidatePreferredCommunicationTxn      
                (CandidateID, PreferredCommunicationID, IsEmail, IsSMS, IsBrowser, CompanyID)        
            SELECT        
                @CandidateID, PreferredCommunicationID, IsEmail, IsSMS, IsBrowser, @CompanyID        
            FROM @CandidatePreferredTxn        
            WHERE PreferredCommunicationID NOT IN (      
                SELECT PreferredCommunicationID        
                FROM CandidatePreferredCommunicationTxn WITH(NOLOCK)        
                WHERE CandidateID = @CandidateID      
            );        
                
            UPDATE cpcTxn        
            SET cpcTxn.IsEmail = a.IsEmail,        
                cpcTxn.IsSMS = a.IsSMS,        
                cpcTxn.IsBrowser = a.IsBrowser       
            FROM CandidatePreferredCommunicationTxn cpcTxn        
            INNER JOIN @CandidatePreferredTxn a        
                ON a.PreferredCommunicationID = cpcTxn.PreferredCommunicationID        
            WHERE cpcTxn.CandidateID = @CandidateID;        
      
             
        END        
      
        SELECT @CandidateID;        
    END TRY        
    BEGIN CATCH             
        EXEC uspErrorHandling;        
    END CATCH;        
      
    SET NOCOUNT OFF;        
END;

GO

