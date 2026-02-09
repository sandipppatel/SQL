CREATE VIEW [dbo].[vv_EmailToCandidateTxn_EmailSentTypeID] 
as
select CandidateID from EmailToCandidateTxn etc with(nolock) 
					inner join EmailToCandidate et with(nolock) 
						on etc.EmailToCandidateID=et.EmailToCandidateID 
				 where et.EmailSentTypeID=2

GO

