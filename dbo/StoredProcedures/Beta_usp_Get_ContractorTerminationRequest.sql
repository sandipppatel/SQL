CREATE PROCEDURE [Beta_usp_Get_ContractorTerminationRequest]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 29/JAN/2019  
 -- Description : Get the Contractor Termination Request  
 --Parameters : Exec [Beta_Usp_Get_ContractorTerminationRequest] 3110,1   
 -- =============================================  
 @EmploymentOATXNID INT = 0  
 ,@CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @CTRID INT=0  
  
   SELECT TOP 1     
    eTXN.EmploymentOATXNID  
    ,CM.CandidateName  
    ,CM.CandidateID  
    ,CM.FirstName AS CandidateFirstName  
    ,CM.LastName AS CandidateLastName  
    ,RM.RequirementID  
    ,RM.RequirementCode  
    ,client.ClientName  
    ,client.ClientID  
    ,CTR.ContractorTerminationRequestID  
    ,WorkOrder = CASE WHEN CTR.WorkOrder IS NULL THEN   
       RM.RequirementCode  
      ELSE   
       CTR.WorkOrder  
     END   
    ,OriginalAssignmentEndDate = CASE WHEN CTR.OriginalAssignmentEndDate IS NULL THEN  
       RM.RequirementCloseTentativeDate  
      ELSE  
       CTR.OriginalAssignmentEndDate  
     END   
    ,ActualAssignmentEndDate = CASE WHEN CTR.ActualAssignmentEndDate IS NULL THEN  
       enddate.EEDate  
      ELSE  
       CTR.ActualAssignmentEndDate  
     END       
    ,CTR.ReasonforTermination as TerminationComments  
    ,CTR.IsCandidateNotified  
    ,CTR.NotifyDate  
    ,CTR.IsItemsReturned  
    ,CTR.Notes  
    ,CTR.ReasonforTerminationID as ReasonforTermination  
    ,(CASE WHEN client.ClientID = 110 THEN 1 ELSE 0 END) As Inhouse  
    ,OAT.OfferAcceptedID  
    ,S.SelectionID  
   FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)  
   LEFT JOIN ContractorTerminationRequest CTR WITH(NOLOCK)  
    ON CTR.EmploymentOATXNID = eTXN.EmploymentOATXNID     
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)  
    ON OAT.OfferAcceptedTXNID = eTXN.OfferAcceptedTXNID  
   INNER JOIN MultipleSelection MS WITH(NOLOCK)  
    ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
   INNER JOIN Selection S WITH(NOLOCK)  
    ON MS.SelectionID = S.SelectionID  
   INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)  
    ON CM.CandidateID = S.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK)  
    ON RM.RequirementID = S.RequirementID  
   INNER JOIN ClientMaster client WITH(NOLOCK)  
    ON client.ClientID = RM.ClientID  
   LEFT OUTER JOIN (  
       SELECT EmploymentOATXNID, MAX(EmploymentExpectedEndDate) AS EEDate  
        FROM EmploymentEnd ED WITH(NOLOCK)   
        WHERE ED.ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)  
               WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)  
        GROUP BY ED.EmploymentOATXNID   
     ) enddate ON enddate.EmploymentOATXNID = eTXN.EmploymentOATXNID  
   WHERE eTXN.EmploymentOATXNID = @EmploymentOATXNID  
   AND eTXN.CompanyID = @CompanyID  
   ORDER BY CTR.ContractorTerminationRequestID DESC  
  
  SELECT UM.DisplayUserName,  
     ContractorTerminationRequestID  
    ,EmploymentOATXNID  
    ,WorkOrder  
    ,OriginalAssignmentEndDate  
    ,ActualAssignmentEndDate  
    ,ReasonforTermination as TerminationComments  
    ,IsCandidateNotified  
    ,NotifyDate  
    ,IsItemsReturned  
    ,Notes  
    ,CTR.CreatedBy  
    ,CTR.CreatedDate  
    ,CTR.ModifiedBy  
    ,CTR.ModifiedDate  
    ,CTR.CompanyID  
    ,CTR.ReasonforTerminationID  
    ,ReasonForTerminationText as ReasonforTerminationText  
  FROM ContractorTerminationRequest CTR WITH(NOLOCK)  
  INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = CTR.CreatedBy  
  LEFT JOIN ReasonForTerminationMaster RTM WITH(NOLOCK) ON RTM.ReasonForTerminationID = CTR.ReasonforTerminationID  
  WHERE CTR.EmploymentOATXNID = @EmploymentOATXNID  
  AND CTR.CompanyID = @CompanyID  
  ORDER BY CTR.ContractorTerminationRequestID DESC     
  
  OPTION (RECOMPILE);  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

