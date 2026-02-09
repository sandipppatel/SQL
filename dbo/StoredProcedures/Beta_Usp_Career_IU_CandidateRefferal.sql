CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateRefferal]
	
/*====================================================================================================
Author		: SHAILESH DESAI
Created On	: 30-09-2020
Description	: [Beta_Usp_Career_IU_CandidateRefferal]
Parameters	: EXEC  [dbo].[Beta_Usp_Career_IU_CandidateRefferal]
				//Will provide you param soon		
====================================================================================================
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.			UpdatedDate			UpdatedBy          Description
1.				27 Oct 2023			Ravisha			   check @RequirementID for null or 0 before inserting in CandidateReferralTxn 
														and send notification to referrer only when @requirementid is 0 or null
----------------------------------------------------------------------------------------------------*/

@CandidateID            INT            = 0,
@ReferByCandidateID		INT             = 0,
@RequirementID			INT             = 0,
@CompanyID				INT				= 0	,
@ReferredName			VARCHAR(100)	= NULL,
@ReferredEmail			VARCHAR(100)	= NULL,
@ReferredPhone			VARCHAR(100)	= NULL,
@BankAccountName		VARCHAR(250)	= NULL,
@BankAccountNumber		VARCHAR(250)	= NULL,
@IFSCCode				VARCHAR(250)	= NULL

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --BEGIN TRANSACTION;
             DECLARE @ID INT;
             IF @CandidateID > 0
			 BEGIN
				IF (@RequirementID IS NOT NULL AND @RequirementID > 0)
				BEGIN
				  INSERT INTO [dbo].CandidateReferralTxn
                     (CandidateID
						,ReferralByCandidateID
						,RequirementID
						,CompanyID
                     )
                     VALUES
                     (@CandidateID
                      ,@ReferByCandidateID
					  ,@RequirementID                   
					  ,@CompanyID
                     );						
				END

			IF (@ReferredName IS NOT NULL OR @ReferredEmail  IS NOT NULL OR @ReferredPhone  IS NOT NULL)
				BEGIN 					
					INSERT INTO [dbo].[CandidateReferral]
						([CandidateID]
						,[ReferredName]
						,[ReferredEmail]
						,[ReferredPhone]
						,[ReferredRelationship]
						,[ClientID]
						,[IsRCIEmployee]
						,CompanyID
						,BankAccountName
						,BankAccountNumber
						,IFSCCode
						)
					VALUES
						(@CandidateID
						,@ReferredName
						,@ReferredEmail
						,REPLACE(@ReferredPhone,'-','')
						,NULL
						,NULL
						,0
						,@CompanyID
						,@BankAccountName
						,@BankAccountNumber
						,@IFSCCode
						)	
						
					IF (@RequirementID IS NULL OR @RequirementID = 0)
					BEGIN
							EXEC Beta_Usp_Career_SendEmailNotificationToReferrer
							@CandidateID,
							@CompanyID;
					END					
				END

				SELECT	1		
			 END;      
		  SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
		 EXEC dbo.uspErrorHandling
		 SELECT 0
             END CATCH;
     END;

GO

