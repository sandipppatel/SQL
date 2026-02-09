
CREATE PROCEDURE [Beta_usp_Get_Offer_Header] 
--Author		: Haresh Kyada
--Created On	: 01/10/2019
--Description	: Offer accepetd header display details
--Parameters	: EXEC  [dbo].[Beta_usp_Get_Offer_Header] 1 ,1051210
@CompanyID TINYINT=0
,@SelectionID INT =0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			SELECT 
				S.SelectionID
				,S.CandidateID
				,S.RequirementID
				,RM.ClientID
				,RM.RequirementCode
				,CLM.ClientName
				,CLM.ClientAccountTypeID
				,JTM.JobTitleText
				,RequirementAddress =CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSE AD.MainAddress +' ' + ad.ZIPCode END

				,cd.CandidateName
				,cd.Mobile
				,cd.Home
				,cd.Work
				,cd.Email
				,CandidateAddress=CD.MainAddress +' '+ cd.ZIPCode
				,cchecks.ClientDivisionID
				,ms.ActionTaken as ActionID 
				,oTxn.OfferAcceptedID
				,eoTxn.EmploymentOATXNID
				,rrw.IsStartRemoteDueToCovid
				,ISNULL(RM.CountryID,1) AS CountryID
				,RM.JobTypeID
			FROM [dbo].Selection S WITH (NOLOCK) 
				--requirement details
				INNER JOIN RequirementMaster  RM WITH (NOLOCK) 
					ON RM.RequirementID=S.RequirementID
				INNER JOIN ClientMaster CLM WITH (NOLOCK) 
					ON CLM.ClientID = RM.ClientID
				LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) 
					ON JTM.JobTitleID=RM.JobTitleID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
					ON RL.RequirementID=rm.RequirementID 
				LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) 
					ON AD.AddressID=RL.AddressID
				INNER JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK)
					ON CD.CandidateID=S.CandidateID
				LEFT JOIN MultipleSelection MS  WITH(NOLOCK)
					ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
				LEFT JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
					ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT JOIN EmploymentOfferAcceptedTXN eoTxn WITH(NOLOCK)
					ON eoTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
				LEFT JOIN (
						SELECT ucc.OfferAcceptedID,ucc.ClientDivisionID,
						ROW_NUMBER() OVER(order BY UserClientCheckID desc)destrank
						FROM UserClientChecks   ucc
					)cchecks ON cchecks.OfferAcceptedID=oTxn.OfferAcceptedID AND cchecks.destrank=1 
				LEFT JOIN RequirementRemoteWork RRW WITH(NOLOCK)
					ON RRW.RequirementID=RM.RequirementID
				WHERE S.SelectionID= @SelectionID 
				AND S.CompanyID=@CompanyID
			
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

