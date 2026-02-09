CREATE PROCEDURE [Beta_usp_Get_Hired_Employment_Document_Tab] 
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Get Single Record of Employment
-- Parameters	: Exec [Beta_usp_Get_Hired_Employment_Document_Tab] 1					
-- =============================================
@EmploymentOATXNID INT=0
,@SelectionID INT=0
,@CompanyID TINYINT=0
AS
	BEGIN
		BEGIN TRY 
			SET NOCOUNT ON; 
			
			IF(@SelectionID<>0)
				BEGIN
					SELECT  S.SelectionID
					,S.CandidateID
					,S.RequirementID
					,Client.ClientAccountTypeID
					,ActionID=ms.ActionTaken
					,oam.OfferAcceptedID
					,AccountManagerID=RUT.AccountManager
					,RM.ClientID 
					,OAM.ContractTypeID
					,eoTXN.EmploymentOATXNID 
					,StartDate=CONVERT(VARCHAR(15),hcclist.StartDate,101)
					,EndDate=CONVERT(VARCHAR(15),hcclist.EndDate,101)
					,hcclist.Comment
					,hcclist.EmailBoardingComment
					,hcclist.IsLoginCreated
					,hcclist.IsFieldGlass
					,hcclist.IsChecked
					,hcclist.IsInsured
					,hcclist.IsEverified
					,hcclist.IsID
					,hcclist.UserName AS Username
					,hcclist.PassWord
					,hcclist.PasswordHashEncoded
					,hcclist.Salt
					,PendingDocument=STUFF(
						(SELECT  '-**-' + vcd.DocumentName
							 FROM vw_ConsultantPendingDocument  vcd 
							 WHERE vcd.ContractTypeID=OAM.ContractTypeID
							 AND vcd.ClientID=RM.ClientID
							 AND vcd.ClientDocumentOnContractID NOT IN
							 (SELECT ISNULL(ClientDocumentOnContractID,0) 
								FROM ClientHiringDocument CHM WITH(NOLOCK)
									WHERE chm.EmploymentOATXNID=eoTXN.EmploymentOATXNID
							) 
							FOR XML PATH ('')), 1, 0, '')
					FROM Selection S WITH(NOLOCK)
						INNER JOIN RequirementMaster RM WITH(NOLOCK) 
							ON RM.RequirementID=S.RequirementID
						INNER JOIN ClientMaster Client WITH(NOLOCK) 
							ON Client.ClientID=RM.ClientID
						LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
							ON RUT.RequirementID=RM.RequirementID
						
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
						
						INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
						
						LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
							ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
						LEFT JOIN HiredCandidateCHKList hcclist WITH(NOLOCK)
							ON hcclist.EmploymentOATXNID=eoTXN.EmploymentOATXNID
						
					 WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID

			END
				
		END TRY
		BEGIN catch
			EXEC dbo.Usperrorhandling 
		END catch; 
	END

GO

