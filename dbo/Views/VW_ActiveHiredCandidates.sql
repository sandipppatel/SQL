CREATE VIEW VW_ActiveHiredCandidates  
-- ===============================================              
-- Author  : chaitali shinde              
-- Create date : 25-July-2025        
-- Description : CAB 11909 - To Send timesheet Notification to Hired payroll Consultant              
-- ================================================
AS      
SELECT       
    CMM.CandidateID,      
    REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + ISNULL(CMM.LastName, '') AS ConsultantName,      
    ISNULL(CMM.Email, '') AS Email,      
    EMM.EmploymentMasterID,      
    EMM.CompanyID      
FROM CandidateMaster CMM WITH (NOLOCK)      
INNER JOIN EmploymentMaster EMM WITH (NOLOCK)      
    ON CMM.CandidateID = EMM.CandidateID      
INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)      
    ON EMM.EmploymentMasterID = EOATXN.EmploymentMasterID      
INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK)      
    ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID      
INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)      
    ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
    AND OAM.HiringStatusID = 2 -- Hired      
INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK)      
    ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID      
INNER JOIN Employment E WITH (NOLOCK)      
    ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID      
INNER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK)      
    ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID      
    AND EPSM.EmploymentProjectStatusMasterID in (1,10,11) -- Current Hired    
LEFT OUTER JOIN (    
     SELECT EmploymentOATXNID,EmploymentExpectedEndDate,    
     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank    
     FROM EmploymentEnd      
     ) a ON a.EmploymentOATXNID = EOATXN.EmploymentOATXNID AND destrank=1    
WHERE ISNULL(CMM.Email, '') <> ''   
   AND (a.EmploymentExpectedEndDate > GETDATE() OR a.EmploymentExpectedEndDate is null);

GO

