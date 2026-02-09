

CREATE PROCEDURE [Beta_Usp_Career_IU_CandidatePlanTxn]
	
/*
Author		: SHAILESH DESAI
Created On	: 25-01-2021
Description	: [Beta_Usp_Career_IU_CandidatePlanTxn]
Parameters	:
			EXEC  [dbo].[Beta_Usp_Career_IU_CandidatePlanTxn]
				//Will provide you param soon		
*/

@PlanID					INT             = 0,
@CandidateID            INT				= 0,
@SelectionID			INT             = 0,
@CoverageTypeID			INT				= 0,
@IsEnrollorDecline		BIT				= 1,
@CarrierID				varchar(50)		=NULL,
@CarrierName			varchar(255)	=NULL,
@Year					INT	=NULL,
@ConsultantType					INT	=NULL,
@EmploymentType					INT	=NULL



AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --BEGIN TRANSACTION;
             DECLARE @ID INT,@InsuranceID INT = 0,@InsuranceTypeID INT = 0;
			 IF(@EmploymentType=0)
				BEGIN
					SET @EmploymentType=1
				END

             IF @CandidateID > 0
				BEGIN
			 			SELECT @InsuranceID = InsurancePlanID , @InsuranceTypeID = InsuranceTypeID FROM InsurancePlan  WITH(NOLOCK) 
						WHERE HealthInsuranceID = @PlanID AND HealthInsuranceCoverageTypeID = @CoverageTypeID AND Year=@Year
						AND ConsultantType=@ConsultantType AND EmploymentType=@EmploymentType

						INSERT INTO [dbo].CandidatePlanTxn
						(CandidateID
							,SelectionID
							,InsurancePlanID
							,CompanyID
							,CreatedDate
							,IsEnrollorDecline
							,Year
						 )
						 VALUES
							 (@CandidateID
							,@SelectionID 
							,@InsuranceID											                  
							,1
							,GetDATE()
							,@IsEnrollorDecline
							,@Year
						 );						 			
						 SET @ID = IDENT_CURRENT('CandidatePlanTxn')
						 SELECT @ID	

						 IF(@ID >0 AND @InsuranceID>0)
							BEGIN
								Declare @ActiveDate datetime = null,@EndDates datetime = null;
								SELECT  @ActiveDate = CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
								,@EndDates = enddate.EEDate					
								FROM Selection S WITH(NOLOCK)
								INNER JOIN RequirementMaster RM WITH(NOLOCK) 
									ON RM.RequirementID=S.RequirementID						
								INNER JOIN MultipleSelection MS WITH(NOLOCK)
									ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
								INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
									ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
								INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
									ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID						
								LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
									ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
								LEFT JOIN Employment EMP WITH(NOLOCK)
									ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
								LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
									ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
								LEFT OUTER JOIN (
									SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
									 FROM EmploymentEnd ED WITH(NOLOCK) 
										where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
																	Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
										Group by ED.EmploymentOATXNID 
								) enddate ON enddate.EmploymentOATXNID = eoTXN.EmploymentOATXNID
								 WHERE S.SelectionID = @SelectionID AND S.CompanyID = 1

									INSERT INTO [dbo].CandidatePlanActive
									(	CandidatePlanTxnID
										,ActiveDate
										,EndDate
										,IsActive
									)
									VALUES
									(	 @ID
										,DATEADD(DAY,1,EOMONTH(DATEADD(Month,1,GETDATE()),-1)) --Add Date 1 Month After first Day Date
										,@EndDates
										,1
									)	
							END
						
						
					 IF(@IsEnrollorDecline = 1)
						BEGIN
							
							
							Declare @StartDate datetime = null,@EndDate datetime = null,@EmploymentOATXNID int = 0;

							SELECT  @StartDate = CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
								,@EndDate = enddate.EEDate	
								,@EmploymentOATXNID = eoTXN.EmploymentOATXNID			
							FROM Selection S WITH(NOLOCK)
								INNER JOIN RequirementMaster RM WITH(NOLOCK) 
									ON RM.RequirementID=S.RequirementID						
								INNER JOIN MultipleSelection MS WITH(NOLOCK)
									ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
								INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
									ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
								INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
									ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID						
								LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
									ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
								LEFT JOIN Employment EMP WITH(NOLOCK)
									ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
								LEFT JOIN EmploymentDetail ED WITH(NOLOCK)
									ON ED.EmploymentOATXNID=eoTXN.EmploymentOATXNID
								LEFT OUTER JOIN (
									SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate
									 FROM EmploymentEnd ED WITH(NOLOCK) 
										where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
																	Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
										Group by ED.EmploymentOATXNID 
							) enddate ON enddate.EmploymentOATXNID = eoTXN.EmploymentOATXNID
							 WHERE S.SelectionID = @SelectionID 
							 AND S.CompanyID = 1



							 DECLARE @IsInsured BIT = 1 ,																
								@Comments VARCHAR(MAX) = 'Consultant take plan from site',    
								@MembershipID  VARCHAR(50) = NULL,
								@CostToCompany NUMERIC(6,2) = 0,
								@OutOfPocket NUMERIC(6,2) = 0,
								@CostToCompanyRateTypeID INT  = 4,
								@OutOfPocketRateTypeID INT = 4,
								@CreatedOrModifiedBy INT = 55,      
								@CompanyID TINYINT = 1
							
							SELECT @OutOfPocket=Price FROM InsurancePlan WITH(NOLOCK) WHERE InsurancePlanID=@InsuranceID


							EXEC [Beta_usp_IU_Employment_HealthInsurance]
												0,
												@EmploymentOATXNID,
												@InsuranceTypeID,
												@PlanID,
												@IsInsured,
												@CoverageTypeID,
												@StartDate,
												@EndDate,
												@Comments,
												@MembershipID,
												@CostToCompany,
												@OutOfPocket,
												@CostToCompanyRateTypeID,
												@OutOfPocketRateTypeID,
												@CreatedOrModifiedBy,
												@CompanyID
							END;	
					ELSE 
						BEGIN
						
							IF((@CarrierName <> NULL  OR @CarrierName<>'')  OR (@CarrierID <> NULL OR @CarrierID<>'')) 
							BEGIN
								IF NOT EXISTS (SELECT 1 FROM CandidateBenefitsDeclinationInfo  WITH(NOLOCK) WHERE CandidatePlanTxnID=@ID)
								BEGIN
									INSERT INTO CandidateBenefitsDeclinationInfo(CarrierID,CarrierName,CandidatePlanTxnID) Values(@CarrierID,@CarrierName,@ID)

								END
								ELSE
									BEGIN
										Update CandidateBenefitsDeclinationInfo SET CarrierID=@CarrierID,CarrierName=@CarrierName WHERE CandidatePlanTxnID=@ID
									END
							END

						END			
				 END; 
			      
			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
			EXEC dbo.uspErrorHandling		 
         END CATCH;
     END;

GO

