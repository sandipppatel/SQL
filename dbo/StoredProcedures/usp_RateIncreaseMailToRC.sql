CREATE PROCEDURE [usp_RateIncreaseMailToRC] 
/*
	Author		:	Nehal and Haresh and Nikita
	Created date:	28-Aug-2014
	Description	:	List of Rate Increase Request Mail to RC ...
 	Parameters	:	Exec [usp_RateIncreaseMailToRC]  141
*/
(
@RateIncreaseRequestID int=0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			select  RIR.RateIncreaseRequestID,
					CM.FirstName,
					CM.LastName,
					RM.RequirementCode,
					ClientM.ClientName,
					UM.DisplayUserName,
					--UM.UserEmail,
					FEM.Email as UserEmail,
					OAM.BillRateFromClient,
					OAM.PayRateToCandidate,
					PTM.PayRateTypeText 
				from RateIncreaseRequest RIR With(NOLOCK)
				inner join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID=RIR.EmploymentOATXNID
				inner join OfferAcceptedTXN OATxn			 WITH(NOLOCK) ON OATxn.OfferAcceptedTXNID=EOATxn.OfferAcceptedTXNID
				inner join OfferAcceptedMaster OAM			 WITH(NOLOCK) ON OAM.OfferAcceptedID=OATxn.OfferAcceptedID
				inner join PayRateTypeMaster PTM			 WITH(NOLOCK) ON OAM.PayRateTypeID=PTM.PayRateTypeID
				inner join MultipleSelection MS				 WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID
				inner join Selection S						 WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
				inner join RequirementMaster RM				 WITH(NOLOCK) ON S.RequirementID=RM.RequirementID
				left outer join RequirementUserTxn RUT		 WITH(NOLOCK) ON RM.RequirementID=RUT.RequirementID
				inner join ClientMaster ClientM				 WITH(NOLOCK) ON ClientM.ClientID=RM.ClientID
				inner join CandidateMaster CM				 WITH(NOLOCK) ON S.CandidateID=CM.CandidateID
				Left outer join UserMaster UM				 WITH(NOLOCK) ON RUT.ResourceCoordinator=UM.UserID	
				inner join FromEmailMaster FEM				 WITH(NOLOCK) 
					ON fem.ClientAccountTypeID=ClientM.ClientAccountTypeID
					and fem.UserID=um.UserID
				where RIR.RateIncreaseRequestID=@RateIncreaseRequestID
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

