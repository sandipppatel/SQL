
CREATE PROCEDURE[usp_SC_GetAll_QBTEmployeeClientwise]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10-FEB-2025
-- Description	: Get All Employee Hire List 
-- =============================================
 @ClientID INT  = 0,
 @CompanyID INT  = 0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	 
		SELECT 	DISTINCT	EOTxn.EmploymentOATXNID,EM.EmploymentMasterID, REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) +'  '+ 
					case when EEDate < Getdate() Then 
						convert(varchar(12),EEDate) 
						else '' END as EmployeeName
					FROM Selection S WITH(NOLOCK)
					inner join SingleSelection SS WITH(NOLOCK)					ON S.SelectionID=SS.SelectionID
					inner join CandidateMaster CM WITH(NOLOCK)					ON CM.CandidateID=S.CandidateID
					inner join RequirementMaster RM WITH(NOLOCK)					ON S.RequirementID=RM.RequirementID
					INNER JOIN FinanceSourceProsClientMapping Map WITH(NOLOCK)		ON Map.ClientID = RM.ClientID
					inner join FinanceClientMaster FCM WITH(NOLOCK)	 			ON Map.FinanceClientID = FCM.FinanceClientID
					inner join MultipleSelection MS WITH(NOLOCK)					ON MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					ON OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)				ON HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)		ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)				ON CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					INNER JOIN Employment E WITH(NOLOCK)						ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT JOIN EmploymentMaster EM WITH(NOLOCK)					ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1
					where SS.ActionID=7 
							AND MS.ActionTaken=7 
							AND ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) >= '2018-12-01'
							and FCM.FinanceClientID = @ClientID
							AND S.CompanyID = @CompanyID 
			
		ORDER BY EmployeeName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

