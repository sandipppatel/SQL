CREATE PROCEDURE [Beta_usp_Report_RangamCares]   
/*  
Author  : Haresh Kyada  
Updated ON. : 05/11/2020  
Description : Summery Report of Rangam Cares Form Fill Details............  
Parameter : Exec Beta_Usp_Report_RangamCares 3  

*/  
  
@FormID INT = 1,  
@EmploymentOATXNID INT = 0,  
@CompanyID INT=0  
AS         
BEGIN            
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON   
   
  IF(@FormID <> 0)  
  BEGIN  
   IF (@FormID = 1)  
    BEGIN  
    SELECT CM.CandidateName  
      ,WorkOrder  
      ,OriginalAssignmentEndDate  
      ,ActualAssignmentEndDate  
      ,ReasonforTermination  
      ,IsCandidateNotified  
      ,NotifyDate  
      ,IsItemsReturned  
      ,Notes  
      ,UM.DisplayUserName  
      ,CTR.CreatedDate  
    FROM ContractorTerminationRequest CTR WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = CTR.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = CTR.CreatedBy  
    WHERE CTR.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND CTR.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 2)  
    BEGIN     
    SELECT CM.CandidateName  
      ,Location  
      ,StartDate  
      ,EndDate  
      ,ReturnDate  
      ,UM.DisplayUserName  
      ,EF.CreatedDate  
    FROM EmployeeFurlough EF WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EF.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EF.CreatedBy  
    WHERE EF.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND EF.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 3)  
    BEGIN  
    SELECT CM.CandidateName  
      ,StartDate  
      ,EndDate  
      ,EVP.EmploymentPurposeText  
      ,UM.DisplayUserName  
      ,EV.CreatedDate  
    FROM EmploymentVerification EV WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EV.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EV.CreatedBy  
     Inner Join EmploymentVerificationPurposeMaster EVP WITH(NOLOCK) ON EVP.EmploymentPurposeID = EV.EmploymentPurposeID  
    WHERE EV.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND EV.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 4)  
    BEGIN  
    SELECT CM.CandidateName       
      ,StartDate  
      ,EndDate  
      ,Rate  
      ,Purpose  
      ,IsComplete  
      ,HRComments  
      ,UM.DisplayUserName  
      ,EC.CreatedDate  
    FROM EmploymentCounselling EC WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EC.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EC.CreatedBy  
    WHERE EC.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND EC.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 5)  
    BEGIN  
    SELECT CM.CandidateName  
      ,StartDate  
      ,EndDate  
      ,EVP.PurposeText  
      ,CourseName  
      ,IsAffectPerformance  
      ,ISNULL(Reason,'-') AS Reason  
      ,UM.DisplayUserName  
      ,ET.CreatedDate  
    FROM EmploymentTraining ET WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ET.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ET.CreatedBy  
     Inner Join EmploymentTrainingPurposeMaster EVP WITH(NOLOCK) ON EVP.EmploymentTrainingPurposeID = ET.EmploymentTrainingPurposeID  
    WHERE ET.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND ET.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 6)  
    BEGIN  
    SELECT   
     CM.CandidateName  
     ,UM.DisplayUserName  
     ,StartDate  
     ,EndDate  
     ,Rate  
     ,ES.CreatedDate AS CreatedDate 
     ,SES.SponsoreshipStatus  
     ,StatusExpiryDate  
     ,STM.SponsoreshipType  
     ,ES.IsApproved   
    FROM EmploymentSponsorship ES WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ES.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ES.CreatedBy  
     Inner Join SponsorshipEmploymentStatus SES WITH(NOLOCK) ON SES.SponsorshipEmploymentStatusID = ES.SponsorshipEmploymentStatusID  
     Inner Join SponsorshipTypeMaster STM WITH(NOLOCK) ON STM.SponsorshipTypeID = ES.SponsorshipTypeID  
    WHERE ES.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND ES.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
   ELSE IF(@FormID = 7)  
    BEGIN  
    SELECT CM.CandidateName  
      ,StartDate  
      ,EndDate  
      ,CurrentShiftTimeStart  
      ,CurrentShiftTimeEnd  
      ,NewShiftTimeStart  
      ,NewShiftTimeEnd  
      ,IsTemporary  
      ,TillDate  
      ,UM.DisplayUserName  
      ,ESC.CreatedDate  
    FROM EmploymentShiftChange ESC WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ESC.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ESC.CreatedBy  
    WHERE ESC.CompanyID= @CompanyID   
      AND ((@EmploymentOATXNID <> 0  
                        AND ESC.EmploymentOATXNID = @EmploymentOATXNID)  
      OR (@EmploymentOATXNID = 0  
                           AND 1 = 1))  
    END  
  
  END  
  
 ELSE IF(@FormID = 0 AND @EmploymentOATXNID <> 0)  
  BEGIN  
   SELECT CM.CandidateName  
     ,WorkOrder  
     ,OriginalAssignmentEndDate  
     ,ActualAssignmentEndDate  
     ,ReasonforTermination  
     ,IsCandidateNotified  
     ,NotifyDate  
     ,IsItemsReturned  
     ,Notes  
     ,UM.DisplayUserName  
     ,CTR.CreatedDate  
   FROM ContractorTerminationRequest CTR WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = CTR.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = CTR.CreatedBy  
   WHERE CTR.CompanyID= @CompanyID   
      AND CTR.EmploymentOATXNID = @EmploymentOATXNID  
  
   SELECT CM.CandidateName  
     ,Location  
     ,StartDate  
     ,EndDate  
     ,ReturnDate  
     ,UM.DisplayUserName  
     ,EF.CreatedDate  
   FROM EmployeeFurlough EF WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EF.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EF.CreatedBy  
    WHERE EF.CompanyID= @CompanyID   
      AND EF.EmploymentOATXNID = @EmploymentOATXNID  
  
   SELECT CM.CandidateName  
     ,StartDate  
     ,EndDate  
     ,EVP.EmploymentPurposeText  
     ,UM.DisplayUserName  
     ,EV.CreatedDate  
   FROM EmploymentVerification EV WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EV.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EV.CreatedBy  
    Inner Join EmploymentVerificationPurposeMaster EVP WITH(NOLOCK) ON EVP.EmploymentPurposeID = EV.EmploymentPurposeID  
    WHERE EV.CompanyID= @CompanyID   
      AND EV.EmploymentOATXNID = @EmploymentOATXNID  
  
   SELECT CM.CandidateName       
     ,StartDate  
     ,EndDate  
     ,Rate  
     ,Purpose  
     ,IsComplete  
     ,HRComments  
     ,UM.DisplayUserName  
     ,EC.CreatedDate  
   FROM EmploymentCounselling EC WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = EC.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = EC.CreatedBy  
    WHERE EC.CompanyID= @CompanyID   
      AND EC.EmploymentOATXNID = @EmploymentOATXNID  
  
   SELECT CM.CandidateName  
     ,StartDate  
     ,EndDate  
     ,EVP.PurposeText  
     ,CourseName  
     ,IsAffectPerformance  
     ,ISNULL(Reason,'-') AS Reason  
     ,UM.DisplayUserName  
     ,ET.CreatedDate  
   FROM EmploymentTraining ET WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ET.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ET.CreatedBy  
    Inner Join EmploymentTrainingPurposeMaster EVP WITH(NOLOCK) ON EVP.EmploymentTrainingPurposeID = ET.EmploymentTrainingPurposeID  
    WHERE ET.CompanyID= @CompanyID   
      AND ET.EmploymentOATXNID = @EmploymentOATXNID  
  
   SELECT   
     CM.CandidateName  
     ,UM.DisplayUserName  
     ,StartDate  
     ,EndDate  
     ,Rate  
     ,ES.CreatedDate AS CreatedDate
     ,SES.SponsoreshipStatus  
     ,StatusExpiryDate  
     ,STM.SponsoreshipType  
     ,ES.IsApproved   
    FROM EmploymentSponsorship ES WITH(NOLOCK)  
     Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ES.EmploymentOATXNID  
     Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
     Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
     Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
     Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
     Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ES.CreatedBy  
     Inner Join SponsorshipEmploymentStatus SES WITH(NOLOCK) ON SES.SponsorshipEmploymentStatusID = ES.SponsorshipEmploymentStatusID  
     Inner Join SponsorshipTypeMaster STM WITH(NOLOCK) ON STM.SponsorshipTypeID = ES.SponsorshipTypeID  
    WHERE ES.CompanyID= @CompanyID   
      AND ES.EmploymentOATXNID = @EmploymentOATXNID  
  
  
   SELECT CM.CandidateName  
      ,StartDate  
      ,EndDate  
      ,CurrentShiftTimeStart  
      ,CurrentShiftTimeEnd  
      ,NewShiftTimeStart  
      ,NewShiftTimeEnd  
      ,IsTemporary  
      ,TillDate  
      ,UM.DisplayUserName  
      ,ESC.CreatedDate  
    FROM EmploymentShiftChange ESC WITH(NOLOCK)  
    Inner Join EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentOATXNID = ESC.EmploymentOATXNID  
    Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID  
    Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
    Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = MS.SelectionID  
    Inner Join vw_CandidateBasicDetail CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID  
    Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = ESC.CreatedBy  
    WHERE ESC.CompanyID= @CompanyID   
      AND ESC.EmploymentOATXNID = @EmploymentOATXNID  
  
  END  
  
  SET NOCOUNT OFF;  
    
 END TRY         
 BEGIN CATCH  
    
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

