CREATE PROCEDURE [Beta_usp_Get_EmploymentShiftChangeDetails]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 23/JAN/2019  
 -- Description : Get the Employment Shift Change Details  
 --Parameters : Exec [Beta_usp_Get_EmploymentShiftChangeDetails] @EmploymentOATXNID=1,1  
 -- =============================================  
 /*----------------------------------------------------------------------------------------------------
	Update History :-
	----------------------------------------------------------------------------------------------------
	SrNo.			UpdatedDate						UpdatedBy                   Description
	1.				5 Feb 2024						Shailesh Desai				Remove Ambiguis column related issue.
	----------------------------------------------------------------------------------------------------*/
 @EmploymentOATXNID INT = 0,  
 @CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   SELECT TOP 1    
    eTXN.EmploymentOATXNID  
    ,CM.CandidateName  
    ,CM.FirstName AS CandidateFirstName  
    ,CM.LastName AS CandidateLastName  
    ,RM.RequirementID  
    ,RM.RequirementCode  
    ,client.ClientName  
      
   FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)  
   LEFT JOIN EmploymentShiftChange CTR WITH(NOLOCK)  
    ON  CTR.EmploymentOATXNID=eTXN.EmploymentOATXNID     
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)  
    ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID  
   INNER JOIN MultipleSelection MS WITH(NOLOCK)  
    ON MS.MultipleSelectionID=OAT.MultipleSelectionID  
   INNER JOIN Selection S WITH(NOLOCK)  
    ON  MS.SelectionID=s.SelectionID  
   INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)  
    ON  CM.CandidateID=S.CandidateID  
   INNER JOIN RequirementMaster RM WITH(NOLOCK)  
    ON  RM.RequirementID=S.RequirementID  
   INNER JOIN ClientMaster client WITH(NOLOCK)  
    ON client.ClientID=RM.ClientID  
   LEFT OUTER JOIN (  
       SELECT EmploymentOATXNID , MAX(EmploymentExpectedEndDate)  AS EEDate  
        FROM EmploymentEnd ED WITH(NOLOCK)   
        where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)  
               Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)  
        Group by ED.EmploymentOATXNID   
     ) enddate ON enddate.EmploymentOATXNID = eTXN.EmploymentOATXNID  
   WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID  
    AND eTXN.CompanyID = @CompanyID  
   ORDER BY CTR.EmploymentOATXNID DESC  
  
  
   SELECT UM.DisplayUserName  
     ,StartDate  
     ,EndDate  
     ,ESC.CreatedDate       
     ,IsTemporary  
     ,CurrentShiftTimeStart  
     ,CurrentShiftTimeEnd  
     ,NewShiftTimeStart  
     ,NewShiftTimeEnd  
     --,ISNULL(CAST(TillDate AS varchar),'--') AS TillDate  
     ,TillDate  
   FROM EmploymentShiftChange ESC WITH(NOLOCK)  
   Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ESC.CreatedBy  
   WHERE ESC.EmploymentOATXNID=@EmploymentOATXNID  
   AND ESC.CompanyID = @CompanyID  
   ORDER BY ESC.EmploymentShiftChangeID DESC  
  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

