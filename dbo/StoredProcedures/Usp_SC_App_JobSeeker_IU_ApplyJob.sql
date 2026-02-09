CREATE PROCEDURE [Usp_SC_App_JobSeeker_IU_ApplyJob]  
-- =============================================  
-- Author  : Toseef   
-- Create date : 06 NOV 2023  
-- Description : Register Job Seeker - Apply  
-- Exec Usp_SC_App_JobSeeker_IU_ApplyJob 1253441,46050,'2','3','1',1,1,106320  
-- =============================================  
/*      
Change History ----------------------------------------------------------------------------      
SrNo.   Changed by		Changed Date    Desc.      
1       Vaibhavi Raval	31 Jan 2025		Updated for UserID = 55 on multipleselection entries
*/    
-- =============================================  
@CandidateID INT = 0,  
@RequirementID INT = 0,  
@DisabilityID INT = NULL,  
@VeteranDisclosureID INT = NULL,  
@EthnicityID INT = NULL,  
@HumanRaceID INT = NULL,  
@GenderID INT = NULL,    
@ResumeID INT = NULL,  
@VeteranServeIDs VARCHAR(255) = NULL  
    
AS  
BEGIN  
 SET NOCOUNT ON;      
    BEGIN TRY    
  
        IF (@CandidateID IS NULL OR @CandidateID = 0)  
        BEGIN  
            SELECT *  
            FROM DBO.UDF_GetSPStatusAndMessage(0, 207);  
            RETURN;  
        END;  
  
     DECLARE @SelectionID INT;  
  DECLARE @ActionID INT, @RoleID INT,@PriorityID INT = 0, @Flag INT = 0,@CompanyID INT = 1,@CreatedOrModifiedBy INT =NULL, @UserID INT = 0

  SET @UserID = 55
  
  IF @CompanyID > 1  
   BEGIN  
     SET @ActionID = 3;--submission  
   END;  
  ELSE  
   BEGIN  
     SET @ActionID = 2;--Prospective  
   END;  
  
        -- BEGIN TRAN;  
              
            IF(NOT EXISTS( SELECT 1 FROM Selection WITH (NOLOCK) WHERE RequirementID = @RequirementID AND CandidateID = @CandidateID))  
                BEGIN  
                    INSERT INTO Selection  
                        (CandidateID,  
                        RequirementID,  
                        SelectionDate,  
                        CompanyID,  
                        PriorityID  
                        ) --Added CompanyID by Drashti on 31st May 2017  
                    VALUES  
                        (@CandidateID,  
                        @RequirementID,  
                        GETDATE(),  
                        @CompanyID,  
                        1  
                        );    --Added CompanyID by Drashti on 31st May 2017  
                      
                --SingleSelection   
                    SET  @SelectionID = IDENT_CURRENT('Selection');  
                    INSERT INTO SingleSelection  
                        (SelectionID,  
                        ActionID,  
                        CompanyID  
                        ) --Added CompanyID by Drashti on 31st May 2017  
                    VALUES  
                        (@SelectionID,  
                        @ActionID,  
                        @CompanyID --Added CompanyID by Drashti on 31st May 2017   
                        );          
                    --MultipleSelection   
                    INSERT INTO MultipleSelection  
                        (ActionTaken,  
                        ActionTakenDate,  
                        UserID,  
                        SelectionID,  
                        CompanyID --Added CompanyID by Drashti on 31st May 2017                            
                        )   
                    VALUES  
                        (@ActionID,  
                        GETDATE(),  
                        @UserID,--SP Auto user
                        @SelectionID,  
                        @CompanyID--Added CompanyID by Drashti on 31st May 2017                
                        );                           
  
                    DECLARE @MultipleSelectionID INT= 0, @ID INT= 0;  
                    SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');  
            
                    IF NOT EXISTS(SELECT 1 FROM ProspectiveTXN WITH (NOLOCK)WHERE MultipleSelectionID = @MultipleSelectionID) AND @ActionID = 2  
                        BEGIN  
                            INSERT INTO [dbo].[ProspectiveMaster]  
                            (ContractTypeID,  
                            ProspectiveDistanceInMiles,  
                            Amount,  
                            PayRateID,  
                            [Availability],  
                            Comments,  
                            CompanyID --Added by Drashti on 31st may 2017  
                            )  
               VALUES  
                            (ISNULL((SELECT TOP 1 ContractTypeID  
                                    FROM RequirementContractTypeTxn WITH (NOLOCK)  
                                    WHERE RequirementID = @RequirementID  
                                    ORDER BY RequirementContractTypeTxnId DESC  
                                ), 5),  
                            10.0,  
                            ISNULL((SELECT PayRateToCandidate FROM RequirementRate WITH (NOLOCK) WHERE RequirementID = @RequirementID), 0)  
                            ,ISNULL((SELECT PayRateTypeID FROM RequirementRate WITH (NOLOCK) WHERE RequirementID = @RequirementID), 1)  
                            ,NULL  
                            ,NULL  
                            ,@CompanyID--Added by Drashti on 31st may 2017  
                            );  
                            SET @ID = IDENT_CURRENT('ProspectiveMaster');  
                            IF(@ID <> 0)  
                                BEGIN  
                                    INSERT INTO [dbo].ProspectiveTXN  
                                    (MultipleSelectionID,  
                                    ProspectiveID,  
                                    CompanyID--Added by Drashti on 31st may 2017  
                                    )  
                                    VALUES  
                                    (@MultipleSelectionID,  
                                    @ID,  
                                    @CompanyID--Added by Drashti on 31st may 2017  
                                    );  
                                END;  
                        END;                                                  
                  
                END;  
                              
            IF @ResumeID>0 AND @SelectionID >0  
                BEGIN  
                    IF NOT EXISTS ( SELECT 1 FROM SelectionResumeTxn WITH (NOLOCK) WHERE SelectionID = @SelectionID)   
                        BEGIN  
                            INSERT INTO [dbo].SelectionResumeTxn(SelectionID,ResumeID)  
                            VALUES(@SelectionID,@ResumeID)  
                        END  
                    ELSE  
                        BEGIN  
                            UPDATE [dbo].SelectionResumeTxn  
                            SET ResumeID =@ResumeID  
                            WHERE SelectionID = @SelectionID  
                        END  
                END  
  
            IF NOT EXISTS(SELECT 1 FROM CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID and RequirementID =@RequirementID and JobActivityTypeID =1)  
                BEGIN  
                    INSERT INTO CandidateRequirementActivityTxn  
                        (CandidateID  
                        ,RequirementID  
                        ,JobActivityTypeID  
                        ,JobActivityDate  
                        ,CompanyID)  
                    VALUES(  
                        @CandidateID,  
                        @RequirementID,  
                        1,  
                        getdate(),  
                        1)  
                END  
  
            IF NOT EXISTS(SELECT 1 FROM CandidateVoluntaryDisclosureTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
                BEGIN  
                    INSERT INTO CandidateVoluntaryDisclosureTxn  
                        (CandidateID  
                        ,DisabilityID  
                        ,IsAuthorizeToDiscuss  
                        ,CompanyID  
                        ,VeteranDisclosureID)  
                    VALUES(@CandidateID,  
                        @DisabilityID,  
                        1,  
                        1,  
                        @VeteranDisclosureID)  
                END  
            ELSE  
                BEGIN  
                    UPDATE CandidateVoluntaryDisclosureTxn   
                        SET   
                            DisabilityID =@DisabilityID,  
                            IsAuthorizeToDiscuss =1,  
                            CompanyID =1,  
                            VeteranDisclosureID =@VeteranDisclosureID  
                        WHERE CandidateID=@CandidateID  
                    END  
  
            IF NOT EXISTS(SELECT 1 FROM CandidateRaceTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
                BEGIN  
                    INSERT INTO CandidateRaceTxn(  
                        CandidateID,  
                        HumanRaceID)  
                    VALUES(  
                        @CandidateID,  
                        @HumanRaceID)  
                END  
            ELSE  
                BEGIN  
                    UPDATE CandidateRaceTxn   
                    SET   
                        HumanRaceID =@HumanRaceID  
                    where CandidateID=@CandidateID  
                END  
  
            IF NOT EXISTS(SELECT 1 FROM CandidateEthnicityTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
                BEGIN  
                    INSERT INTO CandidateEthnicityTxn(  
                        CandidateID,  
                        EthnicityID)  
                    VALUES(  
                        @CandidateID,  
                        @EthnicityID)  
                END  
            ELSE  
                BEGIN  
                    UPDATE CandidateEthnicityTxn   
                    SET EthnicityID =@EthnicityID  
                        WHERE CandidateID=@CandidateID  
                END  
  
            IF NOT EXISTS(SELECT 1 FROM CandidateGenderTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID)  
                BEGIN  
                    INSERT INTO CandidateGenderTxn(  
                        CandidateID,  
                        GenderID)  
                    VALUES(  
                        @CandidateID,  
                        @GenderID)  
                END  
            ELSE  
                BEGIN  
                    UPDATE CandidateGenderTxn   
                    SET   
                        GenderID =@GenderID  
                    where CandidateID=@CandidateID  
                END  
                      
                  
            IF @VeteranDisclosureID > 0 AND (@VeteranDisclosureID = 1 OR @VeteranDisclosureID = 2 OR @VeteranDisclosureID = 5)  
            BEGIN  
                DELETE FROM CandidateVeteranServeTxn WHERE CandidateID = @CandidateID;  
                  
                INSERT INTO CandidateVeteranServeTxn (CandidateID, VeteranServeID)  
                SELECT @CandidateID, CAST([Value] AS INT)  
                FROM dbo.String_Split(@VeteranServeIDs, ',');  
            END;  
  
            -- Need to add Sent Email Logic  
  
        -- COMMIT TRAN;  
  
            SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1,210);  
  
    END TRY  
    BEGIN CATCH  
            SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,215)  
        EXEC uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END;

GO

