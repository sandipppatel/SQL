



CREATE VIEW [dbo].[vw_CandidateBasicDetail] 
/* 
=============================================
Author           : Sandip Patel.
Create date      : DD-MM-YYYY
Description     : For Candidate Basic Detail  .

 

SELECT * FROm [dbo].[ViewName]
----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1,                           04-Aug-2023		            Kunal	                      Added MiddleName,Birthdate,Statename
3.
----------------------------------------------------------------------------------------------------
*/
as
					Select 
					CM.CandidateID,isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') CandidateName
					,Cm.FirstName
					,CM.MiddleName --Added by kunal 
					,cm.LastName
					,Email
					,CM.Birthdate --Added by kunal 
					,SM.StateName   -- Added by kunal
					, CASE WHEN AM.Address1 is null Then 
							  isnull(CTM.CityName, '') + ', ' + isnull(SM.StateShortName, '') + ', ' + COM.CountryShortName  + ' ' + isnull(ZM.ZIPCode, '') 
						ELSE
							isnull(AM.Address1,'') + ',' + isnull(CTM.CityName, '') + ', ' + isnull(SM.StateShortName, '') + ', ' + COM.CountryShortName + ' ' + isnull(ZM.ZIPCode, '') 
						END AS CandidateAddress
					,CM.Home
					,Cm.Fax
					,CM.Mobile
					,CM.Work
					,CM.WorkExt
					,CM.Relocation
					--,isnull(vm.VisaName,'')as VisaName
					--,isnull(cs.MinSalary,0) as MinSalary
					--,isnull(cs.MaxSalary,0) as MaxSalary
					--,isnull(pt.PayRateTypeText,'')as PayRateTypeText
					 ,ZM.ZIPCodeID, ZM.Latitude, ZM.Longitude
					 ,CM.VerifiedByEmail--------------•	For Task:   Task 1462:Highlight Invalid Emails
					 ,CM.IsRAR
					 ,isnull(AM.Address1,'')  [Address]
					 ,isnull(AM.Address2,'')  [Address2]
					 ,isnull(CTM.CityName, '') City
					 ,isnull(SM.StateShortName, '')  [State]
					 ,isnull(ZM.ZIPCode, '') ZipCode
					 ,[Password]
					 ,SM.StateID
					 --,CP.PortalNameID
					 ,CM.ProfileUpdatedOn
					 ,CM.CreatedDate AS CandidateCreatedDate
                    ,ISNULL(COM.CountryID,CM.CountryID)  as CountryID --Toseef - 07/04/2023 - CAB-9157
					,COM.CountryName --Toseef - 07/04/2023 - CAB-9157
					,CM.CompanyID
					,CTM.CityID
					,CTM.CityName
					 from CandidateMaster CM  WITH (NOLOCK) 
					 
					 Left Join CandidateContactTxn CCT WITH (NOLOCK)  on CM.CandidateID = CCT.CandidateID
					 Left Join AddressMaster AM WITH (NOLOCK)  on AM.AddressID = CCT.AddressID
					 LEft JOIN ZIPCodeMaster ZM WITH (NOLOCK) on ZM.ZIPCodeID = Am.ZIPCodeID
					 Left Join CityMaster CTM WITH (NOLOCK) on CTM.CityID = Zm.CityID
					 LEft JOIN StateMaster SM WITH (NOLOCK) on SM.StateID = CTM.StateID
					 LEFT JOIN CountryMaster COM WITH (NOLOCK)  ON SM.CountryID = COM.countryID 
					 --Left JOIN [CandidatePortal] CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID
					-- left join CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID
					--left join VisaMaster VM WITH (NOLOCK) ON vm.VisaID= cv.VisaID
					
					--Left join CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID= cm.CandidateID
					-- left join PayRateTypeMaster  pt WITH (NOLOCK) ON pt.PayRateTypeID= cs.PayRateTypeID

GO

