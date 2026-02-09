
CREATE PROCEDURE[Usp_SC_SupportProvider_I_CandidateBulkApply]  
-- =============================================  
-- Author  :Shilpa 
-- Create date :08/27/2024 
-- Description :Candiate Bulk Apply for Requirement  
-- Command      :EXEC Usp_SC_SupportProvider_I_CandidateBulkApply 178,12  
  
-- =============================================  
@RequirementId  INT = 0,  
@CandidateIds VARCHAR(100) = NULL,  
@CompanyId INT = 0,  
@UserId INT = 0 ,
@SupportProviderID INT = 0
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY  
  DECLARE @ActionID INT = 2,  
					  @SelectionID INT = 0,  
					 @ContractTypeID INT = 0,  
                     @PayRateToCandidate INT = 0,  
					@PayRateID INT = 0,  
					@ProspectiveDistanceInMiles INT = 10,  
					@PriorityID Int= 1;  
                                                   
   DECLARE @tblCandidates AS TABLE  
    (ID INT IDENTITY(1, 1),  
     CandidateId INT  
    );  
          
   INSERT INTO @tblCandidates(CandidateId)  
            SELECT [Value]  
   FROM String_Split(@CandidateIds, ',');  
  
   DECLARE @Min INT= 1, @Max INT= 0;  
            SELECT @Max=COUNT(1) FROM @tblCandidates  
     
   WHILE @Min <= @Max  
    BEGIN  
     DECLARE @CandidateId INT = 0  
       
     SELECT @CandidateId = CandidateId  
     FROM @tblCandidates  
     WHERE ID = @Min;  
  
     IF(NOT EXISTS (SELECT 1  
          FROM Selection WITH (NOLOCK)  
          WHERE RequirementID = @RequirementID  
          AND CandidateID = @CandidateID  
      ))  
       BEGIN  
        INSERT INTO Selection  
         (CandidateID,  
         RequirementID,  
         SelectionDate,  
         CompanyID,  
         PriorityID  
         )  
     VALUES  
   (    
          @CandidateID,  
         @RequirementID,  
          GETDATE(),  
          @CompanyID,  
          @PriorityID  
 );     
                          
        SET  @SelectionID = IDENT_CURRENT('Selection');  
        INSERT INTO SingleSelection  
                                (    
									SelectionID,  
                                   ActionID,  
                                   CompanyID  
                                )   
                                VALUES  
                                (    
								@SelectionID,  
                                   @ActionID,  
                                   @CompanyID   
                                );          
                      
        INSERT INTO MultipleSelection  
                                (    
									ActionTaken,  
                                   ActionTakenDate,  
                                   UserID,  
                                   SelectionID,  
                                   CompanyID                           
                                )     
                                VALUES  
                                (  @ActionID,  
									GETDATE(),  
                                   @UserId,   
                                   @SelectionID,  
                                   @CompanyID                
                                );                           
          
        DECLARE @MultipleSelectionID INT= 0, @ID INT= 0;  
        SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection');  
          
        Set @ContractTypeID = COALESCE ((SELECT Top 1 ContractTypeID  
        FROM RequirementContractTypeTxn WITH (NOLOCK)  
        WHERE RequirementID = @RequirementID  
         ORDER BY RequirementContractTypeTxnId DESC),null)  
          
        SELECT @PayRateToCandidate = PayRateToCandidate,  
         @PayRateID = PayRateTypeID  
        FROM RequirementRate WITH (NOLOCK)  
        WHERE RequirementID = @RequirementID  
          
        IF NOT EXISTS  
          (  
            SELECT 1  
            FROM ProspectiveTXN WITH (NOLOCK)  
            WHERE MultipleSelectionID = @MultipleSelectionID  
           ) AND @ActionID = 2  
         BEGIN  
          INSERT INTO [dbo].[ProspectiveMaster]  
                                        (     
											ContractTypeID,  
                                            ProspectiveDistanceInMiles,  
                                            Amount,  
                                            PayRateID,  
                                            [Availability],  
                                            Comments,  
                                            CompanyID   
                                        )  
                                        VALUES  
                                        (  
											ISNULL(@ContractTypeID , NULL),  
                                            @ProspectiveDistanceInMiles,  
                                            ISNULL(@PayRateToCandidate, 0),  
                                            ISNULL(@PayRateID, 1),  
											NULL,  
											NULL ,  
                                            @CompanyID  
                                        );  
                                        SET @ID = IDENT_CURRENT('ProspectiveMaster');  
           IF(@ID <> 0)  
               BEGIN  
                   INSERT INTO [dbo].ProspectiveTXN  
                   (MultipleSelectionID,  
                    ProspectiveID,  
                    CompanyID  
                   )  
                   VALUES  
                   (@MultipleSelectionID,  
                    @ID,  
                    @CompanyID  
                   );  
               END;  
         END;                                                  
               IF NOT EXISTS  
          (  
            SELECT 1  
            FROM CandidateAppliedBySupportProviderTxn WITH (NOLOCK)  
            WHERE SelectionID = @SelectionID  
           ) AND @ActionID = 2  
         BEGIN  
		 INSERT INTO [dbo].CandidateAppliedBySupportProviderTxn  
                   (SupportProviderID,  
                    SelectionID,  
                    ApproveDeclineBy ,
					CreatedDate
                   )  
                   VALUES  
                   (@SupportProviderID ,
                    @SelectionID,  
                    Null  ,
					GETDATE()
                   );  
		 END

		 END 
  
     SET @Min = @Min + 1;  
    END  
   SELECT @SelectionID;         
         END TRY  
         BEGIN CATCH  
             SELECT 0 as 'select from exception';  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRANSACTION;  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

