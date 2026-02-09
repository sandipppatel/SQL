CREATE PROCEDURE [Beta_usp_IU_OfferReceived]
      
--Author  : Haresh    
--Created On : 12/26/2018    
--Description : insert or update Offer Received details...............    
 ------------------------------------------------  
 --S.NO			Date				 Name			Description   
 --1		 08/01/2025			Srishti Gaur		CABID:11049  
 --2		 16 Jan 2024		Ravisha				Transfer feature CAB 11095
 --------------------------------------------------  
@OfferReceivedID INT=0    
,@IsOfferReceived BIT = 1  
,@OfferReceivedComment NVARCHAR(MAX)='Comment'    
--Offer Received Information     
,@OfferReceivedStartDate DATETIME  = '12/26/2023'  
,@OfferReceivedEndDate DATETIME=NULL    
,@BillRateFromClient NUMERIC(9,2)=110    
,@PayRateToCandidate NUMERIC(9,2)=80    
,@PayRateTypeID INT=4   
,@UserID INT=2326    
,@SelectionID INT=11439961   
,@CompanyID TINYINT=1  
,@PortalNameID INT = 29  
,@IsTransferred BIT = 0  
AS    
     BEGIN    
         BEGIN TRY    
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
             SET NOCOUNT ON;    
             DECLARE @ID INT;    
             DECLARE @MultipleSelectionID INT= 0;    
    DECLARE @CandidateID INT;  
             BEGIN TRAN;    
             --MULTIPLE SELECTION LOG    
            EXEC [dbo].[Beta_usp_IU_MultipleSelection]    
    0,    
    6, -- Offere Received Action Id    
    @UserID,    
    @SelectionID,    
    @CompanyID,    
    @MultipleSelectionID OUTPUT;        
   --=================================   --CABID:11049  
    SELECT @CandidateID = CandidateID           
	FROM Selection WITH (NOLOCK)         
	WHERE SelectionID = @SelectionID;         
	-- Insert or Update CandidatePortal        
	IF @CandidateID IS NOT NULL        
	BEGIN                
	-- Update existing record
         UPDATE CandidatePortal                 
		 SET PortalNameID = @PortalNameID                 
		 WHERE CandidateID = @CandidateID;          
	END;  
    --=================================    
  
             IF NOT EXISTS    
             (    
                 SELECT 1    
                 FROM OfferReceivedTXN WITH (NOLOCK)    
                 WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID    
             )    
                 BEGIN    
                     IF(NOT EXISTS    
                       (    
                           SELECT 1    
                           FROM dbo.OfferReceivedMaster    
                           WHERE OfferReceivedID = @OfferReceivedID AND CompanyID=@CompanyID    
                       ))    
                         BEGIN    
                             INSERT INTO [dbo].OfferReceivedMaster    
                             (IsOfferReceived,    
                              OfferReceivedComment    
         ,CompanyID    
                             )    
                             VALUES    
                             (@IsOfferReceived,    
                              @OfferReceivedComment    
         ,@CompanyID    
                             );    
                             SET @ID = IDENT_CURRENT('OfferReceivedMaster');    
                             IF(@ID <> 0)    
                                 BEGIN    
                                     INSERT INTO [dbo].OfferReceivedTXN    
                                     (MultipleSelectionID,    
                                      OfferReceivedID    
           ,CompanyID    
                                     )    
                                     VALUES    
                                     (@MultipleSelectionID,    
                                      @ID    
           ,@CompanyID    
                                     );    
                                 END;    
                         END;    
                 END;    
             ELSE    
                 BEGIN    
                     SELECT @OfferReceivedID 
= OfferReceivedID    
                     FROM OfferReceivedTXN WITH (NOLOCK)    
                     WHERE MultipleSelectionID = @MultipleSelectionID;    
                     UPDATE [dbo].OfferReceivedMaster    
                       SET    
                           IsOfferReceived = @IsOfferReceived,    
                           OfferReceivedComment = @OfferReceivedComment    
                     WHERE OfferReceivedID = @OfferReceivedID AND CompanyID=@CompanyID;    
                     SET @ID = @OfferReceivedID;    
                 END;    
             IF(@ID <> 0)    
                 BEGIN    
                     IF(@IsOfferReceived = 1)    
                         BEGIN    
                             IF(NOT EXISTS    
                               (    
                                   SELECT 1    
                                   FROM [dbo].OfferReceivedInformation WITH (NOLOCK)    
                                   WHERE OfferReceivedID = @OfferReceivedID AND CompanyID=@CompanyID    
                               ))    
                                 BEGIN    
                                     IF(@OfferReceivedStartDate IS NOT NULL)    
                                         BEGIN                                               INSERT INTO [dbo].OfferReceivedInformation    
                                             (OfferReceivedID,    
                                              OfferReceivedStartDate,    
                                              OfferReceivedEndDate,    
                                              BillRateFromClient,    
                                              PayRateToCandidate,    
                                              PayRateTypeID,    
             CompanyID    
                                             )    
                                             VALUES    
                                             (@ID,    
                                              @OfferReceivedStartDate,    
                                              @OfferReceivedEndDate,    
                                              @BillRateFromClient,    
                                              @PayRateToCandidate,    
                                              @PayRateTypeID,    
             @CompanyID    
                                             );    
                                         END;    
                                 END;    
                             ELSE    
                                 BEGIN    
                                     UPDATE [dbo].OfferReceivedInformation    
                                       SET    
                                           OfferReceivedID = @ID,    
                                           OfferReceivedStartDate = @OfferReceivedStartDate,    
                                           OfferReceivedEndDate = @OfferReceivedEndDate,    
                                           BillRateFromClient = @BillRateFromClient,    
                                           PayRateToCandidate = @PayRateToCandidate,    
                                           PayRateTypeID = @PayRateTypeID    
                                     WHERE OfferReceivedID = @OfferReceivedID AND CompanyID=@CompanyID;    
                                 END;    
                         END;    
                     ELSE    
                         BEGIN    
                             DELETE FROM OfferReceivedInformation    
                             WHERE OfferReceivedID = @OfferReceivedID AND CompanyID=@CompanyID;    
                         END;    
                 END;    
   ----========Single Selection===============================    
    EXEC [dbo].[Beta_usp_IU_SingleSelection]    
    6, -- Offere Received Action Id    
    @SelectionID    
    ,@CompanyID    
   ----========================================================    
    --Added for transferring the candidate from one requirement to another
      IF @IsTransferred = 1  
                 BEGIN  
                     DECLARE @EmploymentOATXNID INT= 0, @LastMultipleSelectionID INT= 0, @CID INT= 0, @RID INT= 0, @EmploymentProjectStatusID INT = 0;  
					 SELECT @EmploymentProjectStatusID = EmploymentProjectStatusMasterID 
					 from EmploymentProjectStatusMaster WITH(NOLOCK) 
					 where EmploymentProjectStatusText = 'Transferred'

                     SELECT @CID =  
                     (  
                         SELECT DISTINCT  
                                CandidateID  
                         FROM Selection S WITH (NOLOCK)  
                              INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID  
                         WHERE MS.MultipleSelectionID = @MultipleSelectionID  
                     );  
                     SELECT @RID =  
                     (  
                         SELECT TOP 1 RequirementID  
                         FROM  
                         (  
                             SELECT TOP 2 RequirementID,  
                                          SelectionID  
         FROM Selection  
                             WHERE CandidateID = @CID  
                             ORDER BY SelectionID ASC  
                         ) x  
                         ORDER BY SelectionID ASC  
                     );  
                     SELECT @LastMultipleSelectionID =  
                     (  
                         SELECT DISTINCT TOP 1 MS.MultipleSelectionID  
                         FROM MultipleSelection MS WITH (NOLOCK)  
                              INNER JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
                         WHERE S.CandidateID = @CID  
                               AND MS.ActionTaken = 7  
                         ORDER BY MS.MultipleSelectionID DESC  
                     );  
                     SELECT @EmploymentOATXNID =  
                     (  
                         SELECT TOP 1 EOAT.EmploymentOATXNID  
                         FROM EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)  
                              INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
                         WHERE MultipleSelectionID = @LastMultipleSelectionID  
                     );  
                     UPDATE EmploymentProjectStatusDetail  
                       SET  
                           EmploymentProjectStatusMasterID = @EmploymentProjectStatusID  
                     WHERE EmploymentOATXNID = @EmploymentOATXNID;  
                     -- Entry in transfer txn table  
                     INSERT INTO TransferredCandidateTxn  
                     (CandidateID,  
                      OldMultipleSelectionID,  
                      NewMultipleSelectionID,  
                      CreatedBy,  
                      CreatedDate  
                     )  
                     VALUES  
                     (@CID,  
                      @LastMultipleSelectionID,  
                      @MultipleSelectionID,  
                      @UserID,  
                      GETDATE()  
                     );  
                 END; 
             SELECT @ID;    
             COMMIT TRAN;    
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
             ROLLBACK TRAN;    
         END CATCH;    
     END;

GO

