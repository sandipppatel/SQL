



CREATE PROCEDURE [usp_GetAll_QBTEmployee]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10-12-2016
-- Description	: Get All Employee Hire List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

 


	 
		SELECT 		DISTINCT	EM.EmploymentMasterID, REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) as EmployeeName 
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					on S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					on CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					on S.RequirementID=RM.RequirementID
					inner join FinanceSourceProsClientMapping CL WITH(NOLOCK)		on RM.ClientID=CL.ClientID
					inner join MultipleSelection MS WITH(NOLOCK)					on MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					on OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)					on OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)					on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)					on HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)					ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)					on CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					INNER JOIN Employment E WITH(NOLOCK)					on EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT JOIN EmploymentMaster EM WITH(NOLOCK)					on EOTxn.EmploymentMasterID = EM.EmploymentMasterID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
			WHERE SS.ActionID=7 
				AND MS.ActionTaken=7 
				--AND CL.ClientAccountTypeID = 1 
				--AND CL.ClientID <> 110 
				AND ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) >= '2018-12-01'
				 
			
		ORDER BY EmployeeName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

