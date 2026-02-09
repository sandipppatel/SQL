        
CREATE       PROCEDURE[dbo].[Usp_SC_IU_CandidateMasterForSource]                   
-- =============================================                    
-- Author  : Vishakha Thorave                   
-- Create date : 18/10/2024                    
-- Description : Insert/update Candidate master for Source Details                   
-- Exec [Usp_SC_IU_CandidateMasterForSource] 1320663, 6, 3, 0, 1081        
    
    
-- =============================================                    
-- Add the parameters for the stored procedure here                    
@CandidateID INT = 0,                    
@CandidateSourceMasterID INT = 0,                    
@CandidateSourceTxnID INT = NULL,                   
@LoginTypeID INT = 0,                   
@UserID INT = 0,                
@SupportProviderID INT = 0,                  
@JobCoach INT = NULL,                  
@EmployerClientID INT = NULL,                  
@OtherCandidateSource VARCHAR(255) = NULL      
AS                    
BEGIN                    
    BEGIN TRY                            
        SET NOCOUNT ON;                  
        DECLARE @RequestType INT = 0;          
        
        -- Adjust CandidateSourceTxnID if it is zero        
        IF (@CandidateSourceTxnID = 0)                  
        BEGIN                  
            SET @CandidateSourceTxnID = NULL                  
        END               
        
        -- Adjust EmployerClientID if it is zero        
        IF (@EmployerClientID = 0)                  
        BEGIN                  
            SET @EmployerClientID = NULL                  
        END                  
        
        -- Update CandidateMaster table        
        UPDATE CandidateMaster                    
        SET                     
            CandidateSourceMasterID = @CandidateSourceMasterID,                    
            CandidateSourceTxnID = @CandidateSourceTxnID,                
            ClientID = @EmployerClientID,                       
            OtherCandidateSource = @OtherCandidateSource,                  
            AssignedJobCoach = CASE         
                                WHEN @JobCoach > 0 THEN @JobCoach         
                                WHEN @JobCoach = 0 AND @SupportProviderID > 0 THEN @UserID         
                                ELSE 0         
                              END                
        WHERE CandidateID = @CandidateID;                    
        
        -- Insert or update CandidateLoginTypeTxn        
        IF (@LoginTypeID IS NOT NULL AND @LoginTypeID <> 0 AND NOT EXISTS (SELECT 1 FROM CandidateLoginTypeTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID))                    
        BEGIN                    
            INSERT INTO CandidateLoginTypeTxn                    
            (LoginTypeID, CandidateID, IsActive, CreatedDate, CreatedBy)                    
            VALUES                    
            (@LoginTypeID, @CandidateID, 1, GETDATE(), @UserID)                    
        END                    
        ELSE                    
        BEGIN                    
            IF (@LoginTypeID IS NOT NULL AND @LoginTypeID <> 0)                    
            BEGIN                    
                UPDATE CandidateLoginTypeTxn                    
                SET         
                    LoginTypeID = @LoginTypeID,                    
                    IsActive = 1,                    
                    ModifiedDate = GETDATE(),                    
                    ModifiedBy = @UserID                    
                WHERE CandidateID = @CandidateID;                  
            END                    
            ELSE                    
            BEGIN                    
                UPDATE CandidateLoginTypeTxn SET IsActive = 0 WHERE CandidateID = @CandidateID                    
            END                    
        END            
        
        -- Add/Update CandidateJobCoachTxn             
        SET @RequestType = (SELECT KeyValue FROM Appconfig WHERE KeyText = 'RequestTypemaster.Approve')          
        
        IF NOT EXISTS (SELECT 1 FROM CandidateJobCoachTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID)                  
            AND EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK) WHERE Userid = @JobCoach AND RoleID IN (4, 5))                  
        BEGIN                  
            INSERT INTO CandidateJobCoachTxn                  
            (CandidateID, UserID, RequestTypeID, RequestedDate, ApprovedDate, IsMyJobCoach)                  
            VALUES                  
            (@CandidateID, @JobCoach, @RequestType, GETDATE(), GETDATE(), 1);                  
        END                    
        ELSE                    
        BEGIN        
            IF EXISTS (SELECT 1 FROM CandidateJobCoachTxn WITH (NOLOCK) WHERE CandidateID = @CandidateID)                  
            BEGIN                  
                UPDATE CandidateJobCoachTxn                  
                SET         
                    RequestTypeID = @RequestType,                  
                    RequestedDate = GETDATE(),                  
                    ApprovedDate = GETDATE(),                  
                    IsMyJobCoach = 1,                  
                    UserID = @JobCoach                  
                WHERE CandidateID = @CandidateID;                  
            END;                  
        END;        
        
        -- When support provider is selected as source, create an entry in CandidateCompanyMaster                  
        IF (@CandidateID > 0)           
        BEGIN                  
            DECLARE @StatusID INT = 2, @IsActive BIT = 1, @IsProviderEditMyProfile BIT = 1;                 
                    
            -- If entry is created by Support provider, then save the user's ID as 'assigned to' (CandidateAssignTxn)        
            IF EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE CompanyID = @SupportProviderID AND UserID = @UserID)                  
            BEGIN                  
                SET @UserID = @UserID;                  
            END                  
        
            EXEC [Usp_SC_SupportProvider_IU_CandidateConnectFromSAATS]         
                @SupportProviderID, @CandidateID, @StatusID, @IsActive, @IsProviderEditMyProfile, @UserID;                  
        END                 
    END TRY                    
        
    BEGIN CATCH                    
        EXEC dbo.uspErrorHandling;                    
    END CATCH;                    
END;

GO

