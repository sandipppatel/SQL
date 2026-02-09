CREATE VIEW [dbo].[Beta_vw_EmploymentExtensionReport]
 
AS
SELECT CMm.CandidateID  	   
      ,ISNULL(NULLIF(CONCAT(FirstName, ' ', LastName), ' '), '') AS CandidateName     
      ,CMm.Email 
	  ,CMM.Mobile
	  ,REQADD.ZIPCode    
      ,REQADD.MainAddress   AS CandidateAddress
	  ,REQADD.CountryName
       ,RM.RequirementID
       ,RequirementCode = CASE    
                                          WHEN(Client.ClientName LIKE '%ITCS%'    
                                               AND (RM.ClientJobCode IS NOT NULL    
                                                    OR RM.ClientJobCode <> ''))    
                                          THEN RM.RequirementCode+' - '+RM.ClientJobCode    
                                          ELSE RM.RequirementCode    
                                      END
      ,JT.JobTitleText
       ,CCm.ContractTypeText
	   ,EMP.IsExtensionReceived
       ,EmploymentStartDate=CONVERT(VARCHAR(15),CASE WHEN EMP.EmploymentStartDate IS NULL THEN OAM.OfferAcceptedStartDate ELSE  EMP.EmploymentStartDate  END ,101)
       ,EmploymentEndDate=CONVERT(VARCHAR(15), OAM.OfferAcceptedEndDate  ,101)
	   ,ExtensionDate=CONVERT(VARCHAR(15), ExtensionReceivedOn  ,101)
       ,PayRate=CASE WHEN EMP.PayRate IS NULL THEN OAM.PayRateToCandidate ELSE EMP.PayRate END
       ,BillRate=CASE WHEN EMP.BillRate IS NULL THEN OAM.BillRateFromClient ELSE EMP.BillRate END 
FROM Selection S WITH(NOLOCK)
INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
LEFT JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
LEFT JOIN RequirementLocation RL WITH(NOLOCK)ON RM.RequirementID=RL.RequirementID
LEFT JOIN Beta_vw_AddressDetail REQADD WITH(NOLOCK)ON REQADD.AddressID=RL.AddressID
INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID=RM.ClientID
LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)ON RUT.RequirementID=RM.RequirementID
INNER JOIN MultipleSelection MS WITH(NOLOCK)ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
INNER JOIN ContraCtTypeMAster CCM WITH (NOLOCK)ON OAM.ContractTypeID=CCM.ContractTypeID
LEFT JOIN OfferAcceptedPerDiem OPER WITH(NOLOCK)ON OPER.OfferAcceptedID=OAM.OfferAcceptedID

LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
LEFT JOIN Employment EMP WITH(NOLOCK)ON EMP.EmploymentOATXNID=eoTXN.EmploymentOATXNID
INNER JOIN CANDIDATEMASTER CMM WITH(NOLOCK) ON CMM.CandidateID = S.CandidateID
WHERE EMP.IsExtensionReceived=1  
--AND (CAST (ExtensionReceivedOn AS DATE) BETWEEN  CAST ('2021-01-01' AS DATE) AND CAST ('2024-12-31' AS DATE))


---------
--SElect * from Employment
--WHERE IsExtensionReceived=1 AND 
--(CAST (ExtensionReceivedOn AS DATE) BETWEEN  CAST ('2021-01-01' AS DATE) AND CAST ('2024-12-31' AS DATE))

GO

