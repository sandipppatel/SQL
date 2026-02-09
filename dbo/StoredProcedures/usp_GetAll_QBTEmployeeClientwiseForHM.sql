

CREATE PROCEDURE [usp_GetAll_QBTEmployeeClientwiseForHM]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 29-07-2021
-- Description	: Get All Employee Hire List Client Wise
-- =============================================
 @UserID Varchar(250)  = NULL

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
					inner join MultipleSelection MS WITH(NOLOCK)					ON MS.SelectionID=S.SelectionID
					inner join OfferAcceptedTXN OAT WITH(NOLOCK)					ON OAT.MultipleSelectionID=MS.MultipleSelectionID
					inner join OfferAcceptedMaster OAM WITH(NOLOCK)				ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
					left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
					inner join HiringStatusMaster HSM WITH(NOLOCK)				ON HSM.HiringStatusID=OAM.HiringStatusID
					LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)		ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					LEFT JOIN CandidateContactTxn CCTX WITH(NOLOCK)				ON CCTX.CandidateID=CM.CandidateID --Change made by Nehal
					LEFT JOIN Employment E WITH(NOLOCK)						ON EOTxn.EmploymentOATXNID=E.EmploymentOATXNID
					LEFT JOIN EmploymentMaster EM WITH(NOLOCK)					ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
					LEFT OUTER JOIN (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
								FROM EmploymentEnd  
                    
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1					
                     INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
                     INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
                     LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
				 --LEFT OUTER JOIN (SELECT TDUT.DelegateUserID, UserID FROM TimesheetDelegateUserTxn TDUT WITH(NOLOCK)
					--			INNER JOIN DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID AND DUT.IsActive = 1 AND (DUT.EndDate IS NULL OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.StartDate AS DATE) AND CAST(DUT.EndDate AS DATE)) AND TDUT.IsDelegateAssign = 2))
					--			Delegate ON Delegate.UserID= UM.UserID 
					where SS.ActionID=7 
							AND MS.ActionTaken=7 
							AND ISNULL(enddate.EEDate,OAM.OfferAcceptedEndDate) >= '2018-12-01'
							--and RM.ClientID = @ClientID
							--AND CHMM.Email = @UserEmail
							AND UM.UserID = @UserID
							--AND (UM.UserID = @UserID OR Delegate.DelegateUserID = @UserID)							
							AND RM.TimeSheetEntryID = 2
			
		ORDER BY EmployeeName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

