CREATE PROCEDURE [Beta_usp_Get_HardwareRequestTxn_Tab] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 12/24/2020
-- Description	: Get Single Record of hardware
-- Parameters	: Exec [Beta_usp_Get_Hired_Employment_Document_Tab] 1					
-- =============================================
@SelectionID INT=0
,@CompanyID TINYINT=0
AS
	BEGIN
		BEGIN TRY 
			SET NOCOUNT ON; 
			
			IF(@SelectionID<>0)
				BEGIN
					SELECT  S.SelectionID
					,S.CandidateID
					,S.RequirementID
					,Client.ClientAccountTypeID
					,ActionID=ms.ActionTaken
					,oam.OfferAcceptedID					
					,RM.ClientID 
					,OAM.ContractTypeID
					,eoTXN.EmploymentOATXNID 					
					,HRT.HardwareRequestID
					,HRT.DepartmentToPurchase
					,HRT.TypeOfComputer
					,HRT.SoftwareToInstall
					,HRT.ReasonForRequest
					,SubmittedDate=CONVERT(VARCHAR(15),HRT.SubmittedDate,101)
					,RequestedDate=CONVERT(VARCHAR(15),HRT.RequestedDate,101)
					,HRT.CreatedBy
					,HRT.CompanyID
					,HRT.IsActive
					,HRT.RequesetStatus
					,RequesetStatusText=CASE WHEN  HRT.RequesetStatus=1 THEN 'Pending' 
						 WHEN HRT.RequesetStatus=2 THEN 'Approved' 
						 WHEN HRT.RequesetStatus=3 THEN 'Reject'
						 END 
					,HRT.CreatedDate
					,HRT.ModifiedBy
					,HRT.ModifiedDate
					FROM Selection S WITH(NOLOCK)
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						INNER JOIN ClientMaster Client WITH(NOLOCK) 
							ON Client.ClientID=RM.ClientID						
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
						
						INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
						
						LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
						LEFT JOIN HiredCandidateCHKList hcclist WITH(NOLOCK)
							ON hcclist.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						LEFT JOIN HardwareRequestTxn HRT WITH(NOLOCK)
							ON HRT.SelectionID=S.SelectionID
					 WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID

			END
				
		END TRY
		BEGIN catch
			EXEC dbo.Usperrorhandling 
		END catch; 
	END

GO

